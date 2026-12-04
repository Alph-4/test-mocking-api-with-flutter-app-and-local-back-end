import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/core/config/app_environment.dart';
import 'package:todo_app/di/injection_container.dart';
import 'package:todo_app/presentation/mvi/todo_intent.dart';

/// Widget permettant de basculer entre l'environnement Dev et Prod.
class EnvironmentSwitch extends ConsumerWidget {
  const EnvironmentSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final environment = ref.watch(environmentProvider);

    debugPrint('EnvironmentSwitch - Current environment: $environment');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          environment == AppEnvironment.dev ? 'Dev' : 'Prod',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 8),
        Switch(
          value: environment == AppEnvironment.prod,
          onChanged: (isProd) {
            ref.read(environmentProvider.notifier).state = isProd
                ? AppEnvironment.prod
                : AppEnvironment.dev;
            ref
                .read(todoViewModelProvider.notifier)
                .sendIntent(const LoadTodosIntent());
          },
        ),
      ],
    );
  }
}
