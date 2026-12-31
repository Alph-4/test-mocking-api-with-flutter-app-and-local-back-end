# Todo List — Flutter + Mock API

A complete Todo List application built with **Flutter**, **Riverpod**, **Dio**, and a local **Node.js** HTTP API.

The project demonstrates Clean Architecture, MVI state management, and switching at runtime between a local development backend and a remote API.

## Features

- View the task list
- Create a new task
- Edit the title and description
- Mark tasks as completed or active
- Delete tasks with a swipe
- Refresh data by pull-to-refresh
- Switch between local and remote environments
- Show success and error notifications

## Technologies

### Front end

- Flutter
- Dart
- Riverpod
- Dio
- Clean Architecture
- MVI pattern

### Back end

- Node.js
- Native HTTP API with no external framework
- Persistent JSON storage in `backend/db.json`

## Architecture

The Flutter client is split into multiple layers:

```text
lib/
├── core/           Shared configuration, networking, and utilities
├── data/           Models, data sources, and repository implementation
├── domain/         Entities, contracts, and use cases
├── di/             Riverpod dependency injection
└── presentation/   UI, state, intents, and MVI ViewModel
```

MVI data flow:

```text
User -> Intent -> ViewModel -> Use Case -> Repository -> API
         |                                      |
         +--------- new application state -------+
```

## Project Structure

```text
backend/
├── db.json          Persisted data
├── package.json
└── server.js        Mock HTTP server

flutter/todo_app/
├── lib/
├── test/
└── pubspec.yaml
```

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Node.js](https://nodejs.org/) 18 or newer
- An emulator, simulator, or Flutter-compatible browser

## Installation

From the repository root:

```bash
git clone <repository-url>
cd test-mocking-api-with-flutter-app-and-local-back-end
```

### 1. Start the local backend

```bash
cd backend
npm start
```

The API is available at `http://localhost:3000`.

The server supports environment variables:

```bash
PORT=3000 DELAY_MS=200 npm start
```

- `PORT`: server port, `3000` by default
- `DELAY_MS`: simulated response delay, `200` ms by default

### 2. Start the Flutter application

In a second terminal:

```bash
cd flutter/todo_app
flutter pub get
flutter run
```

The application starts in the `Dev` environment. Use the environment switch in the app to change between the local API and the remote API.

> On Android Emulator, replace `localhost` with `10.0.2.2` in `lib/core/config/app_config.dart`. On iOS Simulator and in browsers, `localhost` generally works directly.

## REST API

Local base URL: `http://localhost:3000/api/v1`

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/todos` | List all tasks |
| `GET` | `/todos/:id` | Retrieve a task |
| `POST` | `/todos` | Create a task |
| `PATCH` | `/todos/:id` | Update a task |
| `DELETE` | `/todos/:id` | Delete a task |
| `PATCH` | `/todos/toggle/status/:id` | Toggle completed status |

Legacy URLs beginning directly with `/todos` are also supported.

### Response format

```json
{
  "statusCode": 200,
  "data": [],
  "message": "Todos fetched successfully",
  "success": true
}
```

### Create example

```bash
curl -X POST http://localhost:3000/api/v1/todos \
  -H "Content-Type: application/json" \
  -d '{"title":"Learn Flutter","description":"Build a complete application"}'
```

### Simulate an error

Add the `fail` parameter to a request:

```bash
curl "http://localhost:3000/api/v1/todos?fail=500"
```

## Application Environment

The API URLs are centralized in `flutter/todo_app/lib/core/config/app_config.dart`:

- `Dev`: local API on port `3000`
- `Prod`: remote API configured in `AppConfig`

Changing environments automatically recreates the Dio client and reloads the task list.

## Analysis and Tests

From `flutter/todo_app`:

```bash
flutter analyze
flutter test
```

Build a Windows desktop application:

```bash
flutter build windows --debug
```

## License

This project is provided for learning and demonstration purposes.
