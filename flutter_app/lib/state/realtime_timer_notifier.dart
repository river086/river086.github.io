import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/game_command.dart';
import 'game_notifier.dart';
import 'ui_state.dart';

const _monthDurationMs = 60000;

// Owns a single Timer tied to Riverpod's own lifecycle (ref.onDispose),
// rather than relying on a state check inside the tick callback to be the
// only thing that ever stops it -- the TS original's resetGame() never
// called its equivalent of stop(), so the interval kept firing after
// "Play Again" and after game-over. Here, GameNotifier.resetGame() and any
// GameOver event both call stop() explicitly (see game_notifier.dart).
class RealtimeTimerNotifier extends Notifier<void> {
  Timer? _timer;
  DateTime? _lastTick;
  double _progressMs = 0;

  @override
  void build() {
    ref.onDispose(() {
      _timer?.cancel();
    });
  }

  void start() {
    if (_timer != null) return;
    _lastTick = DateTime.now();
    _progressMs = 0;
    ref.read(monthProgressProvider.notifier).set(0);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _progressMs = 0;
    ref.read(monthProgressProvider.notifier).set(0);
  }

  void _tick() {
    if (!ref.read(realtimeModeProvider)) {
      stop();
      return;
    }
    final now = DateTime.now();
    final dt = _lastTick == null ? 0 : now.difference(_lastTick!).inMilliseconds;
    _lastTick = now;

    final modalOpen = ref.read(modalQueueProvider).isNotEmpty;
    final gameOver = ref.read(gameNotifierProvider).gameOver != null;
    final onGameScreen = ref.read(screenProvider) == Screen.game;
    if (modalOpen || gameOver || !onGameScreen) return;

    _progressMs += dt;
    ref.read(monthProgressProvider.notifier).set((_progressMs / _monthDurationMs).clamp(0, 1));
    if (_progressMs >= _monthDurationMs) {
      ref.read(gameNotifierProvider.notifier).dispatch(const AdvanceMonth());
      _progressMs = 0;
      ref.read(monthProgressProvider.notifier).set(0);
    }
  }
}

final realtimeTimerNotifierProvider = NotifierProvider<RealtimeTimerNotifier, void>(RealtimeTimerNotifier.new);
