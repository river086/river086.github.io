import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simlifegame/ui/app.dart';

void main() {
  testWidgets('SimLifeApp boots and shows the Phase 1 placeholder', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SimLifeApp()));

    expect(find.text('Vegas-Life'), findsWidgets);
  });
}
