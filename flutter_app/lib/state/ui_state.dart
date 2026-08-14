import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/game_event.dart';

enum Screen { welcome, profession, game }

enum GameTab { home, money, invest, assets, stats }

// A single queue of modals to show, rather than two independent nullable
// signals rendered unconditionally side by side. Fixes a latent bug in the
// TS original: if AdvanceMonth in December produces both an EventCardDrawn
// and a YearEnded in the same batch, both dialogs could become visible at
// once. Enqueued in the order produced (event card before year review);
// the UI shows one dialog at a time and pops it on dismiss.
sealed class PendingModal {
  const PendingModal();
}

final class PendingEventCardModal extends PendingModal {
  const PendingEventCardModal(this.event);
  final EventCardDrawn event;
}

final class PendingYearReviewModal extends PendingModal {
  const PendingYearReviewModal(this.event);
  final YearEnded event;
}

class ScreenNotifier extends Notifier<Screen> {
  @override
  Screen build() => Screen.welcome;

  void set(Screen screen) => state = screen;
}

final screenProvider = NotifierProvider<ScreenNotifier, Screen>(ScreenNotifier.new);

class TabNotifier extends Notifier<GameTab> {
  @override
  GameTab build() => GameTab.home;

  void set(GameTab tab) => state = tab;
}

final tabProvider = NotifierProvider<TabNotifier, GameTab>(TabNotifier.new);

class ModalQueueNotifier extends Notifier<List<PendingModal>> {
  @override
  List<PendingModal> build() => const [];

  void enqueue(PendingModal modal) => state = [...state, modal];

  void dismissFirst() => state = state.isEmpty ? state : state.sublist(1);

  void clear() => state = const [];
}

final modalQueueProvider = NotifierProvider<ModalQueueNotifier, List<PendingModal>>(ModalQueueNotifier.new);

class RealtimeModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final realtimeModeProvider = NotifierProvider<RealtimeModeNotifier, bool>(RealtimeModeNotifier.new);

class MonthProgressNotifier extends Notifier<double> {
  @override
  double build() => 0;

  void set(double value) => state = value;
}

final monthProgressProvider = NotifierProvider<MonthProgressNotifier, double>(MonthProgressNotifier.new);
