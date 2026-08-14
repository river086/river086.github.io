import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'domain/data_repository.dart';
import 'domain/models/game_event.dart';
import 'persistence/hive_event_store.dart';
import 'persistence/hive_registrar.dart';
import 'state/game_notifier.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataRepository.load();
  await Hive.initFlutter();
  _registerHiveAdapters();
  final box = await Hive.openBox<GameEvent>('eventLog');
  final store = HiveEventStore(box);

  runApp(
    ProviderScope(
      overrides: [eventStoreProvider.overrideWithValue(store)],
      child: const SimLifeApp(),
    ),
  );
}

// hive_ce_generator's project-wide registrar aggregator (which would give a
// single Hive.registerAdapters() call) isn't emitting output in this setup,
// so the 34 adapters generated in hive_registrar.g.dart are registered
// individually here instead. TypeIds are assigned by list position in
// hive_registrar.dart -- append-only, never reorder that list.
void _registerHiveAdapters() {
  Hive
    ..registerAdapter(GameStartedAdapter())
    ..registerAdapter(MonthAdvancedAdapter())
    ..registerAdapter(SalaryPaidAdapter())
    ..registerAdapter(FixedCostsPaidAdapter())
    ..registerAdapter(LoanPaymentAppliedAdapter())
    ..registerAdapter(LoanClearedAdapter())
    ..registerAdapter(LoanExtraPaymentAppliedAdapter())
    ..registerAdapter(EventCardDrawnAdapter())
    ..registerAdapter(RaiseAppliedAdapter())
    ..registerAdapter(StockPurchasedAdapter())
    ..registerAdapter(StockSoldAdapter())
    ..registerAdapter(CryptoPurchasedAdapter())
    ..registerAdapter(CryptoSoldAdapter())
    ..registerAdapter(BankDepositedAdapter())
    ..registerAdapter(BankWithdrawnAdapter())
    ..registerAdapter(CarPurchasedAdapter())
    ..registerAdapter(CarSoldAdapter())
    ..registerAdapter(CarMaintenancePaidAdapter())
    ..registerAdapter(PropertyPurchasedAdapter())
    ..registerAdapter(PropertySoldAdapter())
    ..registerAdapter(PropertyMaintenancePaidAdapter())
    ..registerAdapter(PropertyRentReceivedAdapter())
    ..registerAdapter(PspProjectCreatedAdapter())
    ..registerAdapter(PspTaskAddedAdapter())
    ..registerAdapter(PspTimeRecordedAdapter())
    ..registerAdapter(PspDefectsRecordedAdapter())
    ..registerAdapter(PspConsultingPaidAdapter())
    ..registerAdapter(YearEndedAdapter())
    ..registerAdapter(GameOverAdapter())
    ..registerAdapter(LoanAdapter())
    ..registerAdapter(LoanKindAdapter())
    ..registerAdapter(YearMonthAdapter())
    ..registerAdapter(YearSnapshotAdapter())
    ..registerAdapter(PropertyTypeAdapter());
}
