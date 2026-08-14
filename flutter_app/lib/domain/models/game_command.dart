import 'property_holding.dart';

// Commands: player intents. May be rejected before becoming events.
sealed class GameCommand {
  const GameCommand();
}

final class StartGame extends GameCommand {
  const StartGame({required this.profession});
  final String profession;
}

final class AdvanceMonth extends GameCommand {
  const AdvanceMonth();
}

final class BuyStock extends GameCommand {
  const BuyStock({required this.symbol, required this.shares});
  final String symbol;
  final double shares;
}

final class SellStock extends GameCommand {
  const SellStock({required this.symbol, required this.shares});
  final String symbol;
  final double shares;
}

final class BuyCrypto extends GameCommand {
  const BuyCrypto({required this.symbol, required this.units});
  final String symbol;
  final double units;
}

final class SellCrypto extends GameCommand {
  const SellCrypto({required this.symbol, required this.units});
  final String symbol;
  final double units;
}

final class Deposit extends GameCommand {
  const Deposit({required this.amount});
  final double amount;
}

final class Withdraw extends GameCommand {
  const Withdraw({required this.amount});
  final double amount;
}

final class PayLoanExtra extends GameCommand {
  const PayLoanExtra({required this.loanId, required this.amount});
  final String loanId;
  final double amount;
}

final class BuyCar extends GameCommand {
  const BuyCar({required this.catalogId, required this.financed});
  final String catalogId;
  final bool financed;
}

final class SellCar extends GameCommand {
  const SellCar({required this.carId});
  final String carId;
}

final class BuyProperty extends GameCommand {
  const BuyProperty({required this.propertyType, required this.financed});
  final PropertyType propertyType;
  final bool financed;
}

final class SellProperty extends GameCommand {
  const SellProperty({required this.propertyId});
  final String propertyId;
}

final class PspProjectCreate extends GameCommand {
  const PspProjectCreate({required this.name});
  final String name;
}

final class PspTaskAdd extends GameCommand {
  const PspTaskAdd({required this.title, required this.estimateHours});
  final String title;
  final double estimateHours;
}

final class PspRecordTime extends GameCommand {
  const PspRecordTime({required this.hours});
  final double hours;
}

final class PspRecordDefects extends GameCommand {
  const PspRecordDefects({required this.defects, required this.loc});
  final int defects;
  final int loc;
}

final class PspConsult extends GameCommand {
  const PspConsult();
}
