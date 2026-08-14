import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/state/game_notifier.dart';
import 'package:simlifegame/ui/tabs/assets_tab.dart';

import '../factories/fake_event_store.dart';
import '../factories/fake_random_source.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  testWidgets('shows the no-car placeholder and the car catalog', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventStoreProvider.overrideWithValue(FakeEventStore()),
          randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
        ],
        child: const MaterialApp(home: Scaffold(body: AssetsTab())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("You don't own a car yet."), findsOneWidget);
    final firstCar = DataRepository.cars.values.first;
    expect(find.text(firstCar.name), findsWidgets);
  });
}
