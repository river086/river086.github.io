import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/ui_state.dart';
import 'event_card_modal.dart';
import 'year_review_modal.dart';

// Shows exactly one queued modal at a time (see PendingModal in ui_state.dart
// for why this is a single queue rather than two independently-visible
// signals).
class ModalHost extends ConsumerStatefulWidget {
  const ModalHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ModalHost> createState() => _ModalHostState();
}

class _ModalHostState extends ConsumerState<ModalHost> {
  bool _showing = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<List<PendingModal>>(modalQueueProvider, (previous, next) {
      if (!_showing && next.isNotEmpty) {
        _showNext();
      }
    });
    return widget.child;
  }

  Future<void> _showNext() async {
    final queue = ref.read(modalQueueProvider);
    if (queue.isEmpty) return;
    _showing = true;
    final modal = queue.first;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => switch (modal) {
        PendingEventCardModal(:final event) => EventCardModal(event: event),
        PendingYearReviewModal(:final event) => YearReviewModal(event: event),
      },
    );
    _showing = false;
    if (!mounted) return;
    ref.read(modalQueueProvider.notifier).dismissFirst();
    if (ref.read(modalQueueProvider).isNotEmpty) {
      _showNext();
    }
  }
}
