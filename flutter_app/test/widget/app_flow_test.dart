import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simlifegame/domain/data_repository.dart';
import 'package:simlifegame/state/game_notifier.dart';
import 'package:simlifegame/ui/app.dart';

import '../factories/fake_event_store.dart';
import '../factories/fake_random_source.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await DataRepository.load();
  });

  testWidgets('Welcome -> pick a career -> game shell golden path', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eventStoreProvider.overrideWithValue(FakeEventStore()),
          randomSourceProvider.overrideWithValue(FakeRandomSource.constant(0.5)),
        ],
        child: const SimLifeApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start New Game'));
    await tester.pumpAndSettle();
    expect(find.text('Pick your career'), findsOneWidget);

    await tester.tap(find.text('Electrician').first);
    await tester.pumpAndSettle();

    // Now on the game shell: profession title in the app bar, Home tab visible.
    expect(find.text('Electrician'), findsWidgets);
    expect(find.textContaining('End '), findsOneWidget);

    // Advancing a month should not throw. With this fixed random roll an
    // event card is drawn, so the modal host should surface it as a dialog;
    // dismiss it via Continue to leave the tree clean.
    await tester.tap(find.textContaining('End '));
    await tester.pumpAndSettle();
    final continueButton = find.text('Continue');
    if (continueButton.evaluate().isNotEmpty) {
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
    }
  });
}
