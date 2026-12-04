import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/core/config/app_environment.dart';
import 'package:todo_app/di/injection_container.dart';
import 'package:todo_app/presentation/mvi/parent_mode_state.dart';
import 'package:todo_app/presentation/mvi/todo_intent.dart';
import 'package:todo_app/presentation/view/todo_form_page.dart';
import 'package:todo_app/presentation/widgets/environment_switch.dart';
import 'package:todo_app/presentation/widgets/todo_item.dart';

class TodoPageView extends ConsumerStatefulWidget {
  const TodoPageView({super.key});

  @override
  ConsumerState<TodoPageView> createState() => _TodoPageViewState();
}

/// Page principale affichant la liste des todos.
class _TodoPageViewState extends ConsumerState<TodoPageView> {
  StreamSubscription<ParentModeEffect>? _effectSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = ref.read(todoViewModelProvider.notifier);
      viewModel.sendIntent(const LoadTodosIntent());
      _effectSub = viewModel.effects.listen((effect) async {
        if (!mounted) return;
        switch (effect) {
          case ShowErrorSnackBarEffect(:final message):
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          case ShowSuccessSnackBarEffect(:final message):
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(message), backgroundColor: Colors.green),
              );
        }
      });
    });
  }

  @override
  void dispose() {
    _effectSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(todoViewModelProvider);
    final viewModel = ref.read(todoViewModelProvider.notifier);
    final environment = ref.watch(environmentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo List'),
        actions: [
          const EnvironmentSwitch(),
          const SizedBox(width: 16),
          Text(
            environment == AppEnvironment.dev ? 'LOCAL' : 'DISTANT',
            style: TextStyle(
              fontSize: 12,
              color: environment == AppEnvironment.dev
                  ? Colors.green
                  : Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: state.isLoading && state.todos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                viewModel.sendIntent(const LoadTodosIntent());
              },
              child: state.todos.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Aucun todo pour le moment',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: state.todos.length,
                      itemBuilder: (context, index) {
                        return TodoItem(todo: state.todos[index]);
                      },
                    ),
            ),
      floatingActionButton: Row(
        spacing: 16,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            backgroundColor: const Color.fromARGB(255, 243, 213, 248),
            onPressed: () async {
              ref
                  .read(todoViewModelProvider.notifier)
                  .sendIntent(const LoadTodosIntent());
            },
            child: const Icon(Icons.refresh),
          ),
          FloatingActionButton(
            onPressed: () async {
              final created = await Navigator.of(context).push<bool>(
                MaterialPageRoute(builder: (_) => const TodoFormPage()),
              );
              if (!context.mounted) return;
              debugPrint('Returned from TodoFormPage with created: $created');
              if (created == true) {
                ref
                    .read(todoViewModelProvider.notifier)
                    .sendIntent(const LoadTodosIntent());
              }
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
