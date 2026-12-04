import http from "node:http";
import fs from "node:fs/promises";
import path from "node:path";
import crypto from "node:crypto";

const PORT = Number(process.env.PORT || 3000);
const DELAY_MS = Number(process.env.DELAY_MS || 200);
const DB_PATH = path.resolve("./db.json");

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

function sendJson(res, statusCode, payload) {
  res.writeHead(statusCode, {
    "Content-Type": "application/json; charset=utf-8",
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET,POST,PATCH,DELETE,OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type,Authorization",
  });
  res.end(JSON.stringify(payload, null, 2));
}

function envelope(statusCode, data, message, success = statusCode < 400) {
  return { statusCode, data, message, success };
}

async function readDb() {
  try {
    const raw = await fs.readFile(DB_PATH, "utf-8");
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed.todos) ? parsed : { todos: [] };
  } catch (err) {
    if (err.code === "ENOENT") {
      const initialDb = { todos: [] };
      await writeDb(initialDb);
      return initialDb;
    }
    throw err;
  }
}

async function writeDb(data) {
  await fs.writeFile(DB_PATH, JSON.stringify(data, null, 2), "utf-8");
}

async function readBody(req) {
  const chunks = [];
  for await (const chunk of req) chunks.push(chunk);
  if (chunks.length === 0) return {};
  return JSON.parse(Buffer.concat(chunks).toString("utf-8"));
}

function parseTodoPath(pathname) {
  // Normalise un éventuel slash final (sauf racine "/")
  const cleanPath =
    pathname.length > 1 ? pathname.replace(/\/+$/, "") : pathname;
  // Supporte /api/v1/todos/... et /todos/...
  const normalized = cleanPath.replace(/^\/api\/v1(?=\/todos(?:\/|$))/, "");

  const toggleMatch = normalized.match(/^\/todos\/toggle\/status\/([^/]+)$/);
  if (toggleMatch) {
    return { kind: "toggle", id: decodeURIComponent(toggleMatch[1]) };
  }

  const itemMatch = normalized.match(/^\/todos\/([^/]+)$/);
  if (itemMatch) {
    return { kind: "item", id: decodeURIComponent(itemMatch[1]) };
  }

  const collectionMatch = normalized.match(/^\/todos$/);
  if (collectionMatch) {
    return { kind: "collection", id: null };
  }

  return null;
}

const server = http.createServer(async (req, res) => {
  if (req.method === "OPTIONS") {
    return sendJson(res, 204, "");
  }

  const url = new URL(req.url || "/", `http://localhost:${PORT}`);
  const failCode = Number(url.searchParams.get("fail") || 0);

  await sleep(DELAY_MS);

  if (failCode >= 400) {
    return sendJson(
      res,
      failCode,
      envelope(failCode, null, `Simulated error ${failCode}`, false),
    );
  }

  const route = parseTodoPath(url.pathname);
  if (!route) {
    return sendJson(res, 404, envelope(404, null, "Route not found", false));
  }

  try {
    const db = await readDb();

    // 1. PATCH /todos/toggle/status/{todoId}
    if (route.kind === "toggle") {
      if (req.method !== "PATCH") {
        return sendJson(
          res,
          405,
          envelope(405, null, "Method not allowed", false),
        );
      }

      const idx = db.todos.findIndex((t) => t._id === route.id);
      if (idx === -1) {
        return sendJson(res, 404, envelope(404, null, "Todo not found", false));
      }

      db.todos[idx] = {
        ...db.todos[idx],
        isDone: !Boolean(db.todos[idx].isDone),
        updatedAt: new Date().toISOString(),
      };
      await writeDb(db);

      return sendJson(
        res,
        200,
        envelope(200, db.todos[idx], "Todo status toggled successfully"),
      );
    }

    // 2. GET /todos & POST /todos/
    if (route.kind === "collection") {
      if (req.method === "GET") {
        return sendJson(
          res,
          200,
          envelope(200, db.todos, "Todos fetched successfully"),
        );
      }

      if (req.method === "POST") {
        const body = await readBody(req);
        if (
          !body.title ||
          typeof body.title !== "string" ||
          !body.title.trim()
        ) {
          return sendJson(
            res,
            400,
            envelope(400, null, "title is required", false),
          );
        }

        const now = new Date().toISOString();
        const newTodo = {
          _id: crypto.randomBytes(12).toString("hex"),
          title: body.title.trim(),
          description:
            typeof body.description === "string" ? body.description.trim() : "",
          isDone: Boolean(body.isDone),
          createdAt: now,
          updatedAt: now,
          __v: 0,
        };

        db.todos.unshift(newTodo);
        await writeDb(db);

        return sendJson(
          res,
          201,
          envelope(201, newTodo, "Todo created successfully"),
        );
      }

      return sendJson(
        res,
        405,
        envelope(405, null, "Method not allowed", false),
      );
    }

    // 3. GET /todos/{todoId}, PATCH /todos/{todoId}, DELETE /todos/{todoId}
    if (route.kind === "item") {
      const idx = db.todos.findIndex((t) => t._id === route.id);
      if (idx === -1) {
        return sendJson(res, 404, envelope(404, null, "Todo not found", false));
      }

      if (req.method === "GET") {
        return sendJson(
          res,
          200,
          envelope(200, db.todos[idx], "Todo fetched successfully"),
        );
      }

      if (req.method === "PATCH") {
        const body = await readBody(req);
        db.todos[idx] = {
          ...db.todos[idx],
          ...(typeof body.title === "string"
            ? { title: body.title.trim() }
            : {}),
          ...(typeof body.description === "string"
            ? { description: body.description.trim() }
            : {}),
          ...(typeof body.isDone === "boolean" ? { isDone: body.isDone } : {}),
          updatedAt: new Date().toISOString(),
        };
        await writeDb(db);

        return sendJson(
          res,
          200,
          envelope(200, db.todos[idx], "Todo updated successfully"),
        );
      }

      if (req.method === "DELETE") {
        const [deleted] = db.todos.splice(idx, 1);
        await writeDb(db);

        return sendJson(
          res,
          200,
          envelope(200, deleted, "Todo deleted successfully"),
        );
      }

      return sendJson(
        res,
        405,
        envelope(405, null, "Method not allowed", false),
      );
    }

    return sendJson(res, 404, envelope(404, null, "Route not found", false));
  } catch (err) {
    const statusCode = err instanceof SyntaxError ? 400 : 500;
    return sendJson(
      res,
      statusCode,
      envelope(statusCode, null, err.message || "Internal server error", false),
    );
  }
});

server.listen(PORT, "0.0.0.0", () => {
  console.log(`Mock Todo API running on http://localhost:${PORT}`);
});
