import 'package:flutter/material.dart';

import '../../domain/data_repository.dart';
import '../../domain/models/game_event.dart';
import '../format.dart';

const _eventIcons = {
  'travel_trip': '✈️',
  'car_repair': '🔧',
  'bonus': '🎉',
  'medical_expense': '🩺',
  'friend_wedding': '💒',
  'no_event': '🌤',
};

class EventCardModal extends StatelessWidget {
  const EventCardModal({super.key, required this.event});

  final EventCardDrawn event;

  @override
  Widget build(BuildContext context) {
    final detail = DataRepository.events.where((e) => e.id == event.cardId).firstOrNull;
    final icon = _eventIcons[event.cardId] ?? '📰';
    final cashIsCost = event.cashImpact > 0;

    return AlertDialog(
      title: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(event.description, textAlign: TextAlign.center),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (detail != null) Text(detail.detailedDescription, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (event.cashImpact != 0)
                _Impact(
                  label: 'Cash',
                  value: money(-event.cashImpact, sign: true),
                  positive: !cashIsCost,
                ),
              if (event.happinessImpact != 0)
                _Impact(
                  label: 'Happiness',
                  value: '${event.happinessImpact >= 0 ? '+' : ''}${event.happinessImpact}',
                  positive: event.happinessImpact >= 0,
                ),
            ],
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _Impact extends StatelessWidget {
  const _Impact({required this.label, required this.value, required this.positive});

  final String label;
  final String value;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final color = positive ? Colors.green : Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
