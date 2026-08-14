import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/domain/events_engine.dart';

import '../factories/fake_random_source.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  group('drawEventCard', () {
    test('returns null when every card is on cooldown', () {
      final cooldowns = {for (final e in DataRepository.events) e.id: 999};
      final card = drawEventCard(cooldowns, FakeRandomSource.constant(0.5));
      expect(card, isNull);
    });

    test('never returns the no_event sentinel card itself', () {
      for (var i = 0; i < 20; i++) {
        final card = drawEventCard({}, FakeRandomSource.constant(i / 20));
        expect(card?.id, isNot('no_event'));
      }
    });

    test('a card on cooldown is never drawn', () {
      final firstCard = DataRepository.events.first;
      final cooldowns = {firstCard.id: 5};
      for (var i = 0; i < 20; i++) {
        final card = drawEventCard(cooldowns, FakeRandomSource.constant(i / 20));
        expect(card?.id, isNot(firstCard.id));
      }
    });
  });
}
