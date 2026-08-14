import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/commands.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/domain/models/game_command.dart';
import 'package:simlifegame/domain/models/game_event.dart';
import 'package:simlifegame/domain/models/game_over_info.dart';
import 'package:simlifegame/domain/models/game_state.dart';
import 'package:simlifegame/domain/reducer.dart';

import '../factories/fake_random_source.dart';
import '../factories/game_state_factory.dart';

// 0.9 reliably lands the weighted draw on the events.json `no_event` bucket
// (cumulative weight of the five real cards is 2.2 of a 4.2 total, so any
// roll above ~0.524 selects no_event) -- see events_engine_test.dart for the
// draw mechanics themselves.
const _noEventRoll = 0.9;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  group('StartGame', () {
    test('produces GameStarted with fixed costs and a student loan', () {
      final fixedClock = Clock.fixed(DateTime(2000));
      final events = withClock(
        fixedClock,
        () => handleCommand(
          GameState.initial,
          const StartGame(profession: 'software_dev'),
          FakeRandomSource.constant(0.5),
        ),
      );
      expect(events, hasLength(1));
      final event = events.single as GameStarted;
      expect(event.profession, 'software_dev');
      expect(event.initialLoans, hasLength(1));
      expect(event.fixedCosts, DataRepository.getProfession('software_dev')!.fixedCosts.food +
          DataRepository.getProfession('software_dev')!.fixedCosts.housing + 410);
    });

    test('rejects starting a second game', () {
      final started = getMockGameState(professionId: 'software_dev');
      final events = handleCommand(
        started,
        const StartGame(profession: 'electrician'),
        FakeRandomSource.constant(0.5),
      );
      expect(events, isEmpty);
    });

    test('rejects an unknown profession id', () {
      final events = handleCommand(
        GameState.initial,
        const StartGame(profession: 'not_a_real_job'),
        FakeRandomSource.constant(0.5),
      );
      expect(events, isEmpty);
    });

    test('rejects all commands after game over', () {
      final gameOverState = getMockGameState(gameOver: const GameOverInfo(reason: 'test'));
      expect(
        handleCommand(gameOverState, const AdvanceMonth(), FakeRandomSource.constant(0.5)),
        isEmpty,
      );
    });
  });

  group('AdvanceMonth sequencing', () {
    GameState startedState() => reduce(
          GameState.initial,
          const GameStarted(
            profession: 'software_dev',
            startingSalary: 120000,
            fixedCosts: 3000,
            initialLoans: [],
            timestamp: 0,
          ),
        );

    test('emits SalaryPaid, FixedCostsPaid, MonthAdvanced when no loans/events', () {
      final events = withClock(
        Clock.fixed(DateTime(2000)),
        () => handleCommand(startedState(), const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
      );
      final types = events.map((e) => e.runtimeType).toList();
      expect(types, contains(SalaryPaid));
      expect(types, contains(FixedCostsPaid));
      expect(types, contains(MonthAdvanced));
      expect(types, isNot(contains(EventCardDrawn)));
    });

    test('emits RaiseApplied at year boundary (month 12)', () {
      final state = startedState().copyWith(currentMonth: 12);
      final events = withClock(
        Clock.fixed(DateTime(2000)),
        () => handleCommand(state, const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
      );
      expect(events.any((e) => e is RaiseApplied), isTrue);
    });

    test('triggers GameOver after 6 consecutive months of negative cash', () {
      final state = startedState().copyWith(
        grossAnnual: 0,
        fixedCosts: 1000,
        portfolio: GameState.initial.portfolio.copyWith(cash: -5000),
        negativeCashStreak: 5,
      );
      final events = withClock(
        Clock.fixed(DateTime(2000)),
        () => handleCommand(state, const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
      );
      expect(events.any((e) => e is GameOver), isTrue);
    });

    test(
      'year-end snapshot reflects the ending year, not next year post-raise (bug regression)',
      () {
        // Regression guard: the snapshot for year N must use year N's salary
        // and prices, captured before RaiseApplied/MonthAdvanced roll the
        // state into year N+1.
        final state = startedState().copyWith(currentMonth: 12, grossAnnual: 100000);
        final events = withClock(
          Clock.fixed(DateTime(2000)),
          () => handleCommand(state, const AdvanceMonth(), FakeRandomSource.constant(_noEventRoll)),
        );
        final raise = events.whereType<RaiseApplied>().single;
        final yearEnded = events.whereType<YearEnded>().single;
        expect(yearEnded.snapshot.year, state.currentYear);
        expect(yearEnded.snapshot.grossAnnual, state.grossAnnual);
        expect(yearEnded.snapshot.grossAnnual, isNot(raise.newAnnualSalary));
      },
    );
  });
}
