import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/error_notifier.dart';
import '../state/game_notifier.dart';
import '../state/ui_state.dart';
import 'modals/modal_host.dart';
import 'screens/game_over_screen.dart';
import 'screens/game_shell.dart';
import 'screens/profession_picker_screen.dart';
import 'screens/welcome_screen.dart';

class SimLifeApp extends StatelessWidget {
  const SimLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vegas-Life',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo), useMaterial3: true),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const _Root(),
    );
  }
}

class _Root extends ConsumerWidget {
  const _Root();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<String?>(errorNotifierProvider, (previous, next) {
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next)));
        ref.read(errorNotifierProvider.notifier).clear();
      }
    });

    final gameState = ref.watch(gameNotifierProvider);
    if (gameState.gameOver != null) {
      return const GameOverScreen();
    }

    return ModalHost(
      child: switch (ref.watch(effectiveScreenProvider)) {
        Screen.welcome => const WelcomeScreen(),
        Screen.profession => const ProfessionPickerScreen(),
        Screen.game => const GameShell(),
      },
    );
  }
}
