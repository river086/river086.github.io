import 'package:hive_ce/hive.dart';

import '../domain/models/game_event.dart';
import '../domain/models/loan.dart';
import '../domain/models/property_holding.dart';
import '../domain/models/year_month.dart';
import '../domain/models/year_snapshot.dart';

part 'hive_registrar.g.dart';

// hive_ce assigns typeIds by POSITION in this list (starting at 0) -- there
// is no per-entry typeId argument. That makes this list append-only once
// shipped: never reorder or remove an entry, only ever add new ones at the
// end, or existing persisted event logs become unreadable.
@GenerateAdapters([
  AdapterSpec<GameStarted>(),
  AdapterSpec<MonthAdvanced>(),
  AdapterSpec<SalaryPaid>(),
  AdapterSpec<FixedCostsPaid>(),
  AdapterSpec<LoanPaymentApplied>(),
  AdapterSpec<LoanCleared>(),
  AdapterSpec<LoanExtraPaymentApplied>(),
  AdapterSpec<EventCardDrawn>(),
  AdapterSpec<RaiseApplied>(),
  AdapterSpec<StockPurchased>(),
  AdapterSpec<StockSold>(),
  AdapterSpec<CryptoPurchased>(),
  AdapterSpec<CryptoSold>(),
  AdapterSpec<BankDeposited>(),
  AdapterSpec<BankWithdrawn>(),
  AdapterSpec<CarPurchased>(),
  AdapterSpec<CarSold>(),
  AdapterSpec<CarMaintenancePaid>(),
  AdapterSpec<PropertyPurchased>(),
  AdapterSpec<PropertySold>(),
  AdapterSpec<PropertyMaintenancePaid>(),
  AdapterSpec<PropertyRentReceived>(),
  AdapterSpec<PspProjectCreated>(),
  AdapterSpec<PspTaskAdded>(),
  AdapterSpec<PspTimeRecorded>(),
  AdapterSpec<PspDefectsRecorded>(),
  AdapterSpec<PspConsultingPaid>(),
  AdapterSpec<YearEnded>(),
  AdapterSpec<GameOver>(),
  AdapterSpec<Loan>(),
  AdapterSpec<LoanKind>(),
  AdapterSpec<YearMonth>(),
  AdapterSpec<YearSnapshot>(),
  AdapterSpec<PropertyType>(),
])
class HiveAdapters {}
