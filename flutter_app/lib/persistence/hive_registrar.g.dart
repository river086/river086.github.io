// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_registrar.dart';

// **************************************************************************
// AdaptersGenerator
// **************************************************************************

class GameStartedAdapter extends TypeAdapter<GameStarted> {
  @override
  final typeId = 0;

  @override
  GameStarted read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GameStarted(
      profession: fields[0] as String,
      startingSalary: (fields[1] as num).toDouble(),
      fixedCosts: (fields[2] as num).toDouble(),
      initialLoans: (fields[3] as List).cast<Loan>(),
      timestamp: (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, GameStarted obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.profession)
      ..writeByte(1)
      ..write(obj.startingSalary)
      ..writeByte(2)
      ..write(obj.fixedCosts)
      ..writeByte(3)
      ..write(obj.initialLoans)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameStartedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MonthAdvancedAdapter extends TypeAdapter<MonthAdvanced> {
  @override
  final typeId = 1;

  @override
  MonthAdvanced read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MonthAdvanced(timestamp: (fields[0] as num).toInt());
  }

  @override
  void write(BinaryWriter writer, MonthAdvanced obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthAdvancedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SalaryPaidAdapter extends TypeAdapter<SalaryPaid> {
  @override
  final typeId = 2;

  @override
  SalaryPaid read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SalaryPaid(
      gross: (fields[0] as num).toDouble(),
      net: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, SalaryPaid obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.gross)
      ..writeByte(1)
      ..write(obj.net)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SalaryPaidAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FixedCostsPaidAdapter extends TypeAdapter<FixedCostsPaid> {
  @override
  final typeId = 3;

  @override
  FixedCostsPaid read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FixedCostsPaid(
      amount: (fields[0] as num).toDouble(),
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, FixedCostsPaid obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.amount)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FixedCostsPaidAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LoanPaymentAppliedAdapter extends TypeAdapter<LoanPaymentApplied> {
  @override
  final typeId = 4;

  @override
  LoanPaymentApplied read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoanPaymentApplied(
      loanId: fields[0] as String,
      interest: (fields[1] as num).toDouble(),
      principal: (fields[2] as num).toDouble(),
      timestamp: (fields[3] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, LoanPaymentApplied obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.loanId)
      ..writeByte(1)
      ..write(obj.interest)
      ..writeByte(2)
      ..write(obj.principal)
      ..writeByte(3)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanPaymentAppliedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LoanClearedAdapter extends TypeAdapter<LoanCleared> {
  @override
  final typeId = 5;

  @override
  LoanCleared read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoanCleared(
      loanId: fields[0] as String,
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, LoanCleared obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.loanId)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanClearedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LoanExtraPaymentAppliedAdapter
    extends TypeAdapter<LoanExtraPaymentApplied> {
  @override
  final typeId = 6;

  @override
  LoanExtraPaymentApplied read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LoanExtraPaymentApplied(
      loanId: fields[0] as String,
      principal: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, LoanExtraPaymentApplied obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.loanId)
      ..writeByte(1)
      ..write(obj.principal)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanExtraPaymentAppliedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EventCardDrawnAdapter extends TypeAdapter<EventCardDrawn> {
  @override
  final typeId = 7;

  @override
  EventCardDrawn read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EventCardDrawn(
      cardId: fields[0] as String,
      description: fields[1] as String,
      cashImpact: (fields[2] as num).toDouble(),
      happinessImpact: (fields[3] as num).toInt(),
      cooldown: (fields[4] as num).toInt(),
      timestamp: (fields[5] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, EventCardDrawn obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.cardId)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.cashImpact)
      ..writeByte(3)
      ..write(obj.happinessImpact)
      ..writeByte(4)
      ..write(obj.cooldown)
      ..writeByte(5)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventCardDrawnAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RaiseAppliedAdapter extends TypeAdapter<RaiseApplied> {
  @override
  final typeId = 8;

  @override
  RaiseApplied read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RaiseApplied(
      newAnnualSalary: (fields[0] as num).toDouble(),
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, RaiseApplied obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.newAnnualSalary)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RaiseAppliedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StockPurchasedAdapter extends TypeAdapter<StockPurchased> {
  @override
  final typeId = 9;

  @override
  StockPurchased read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StockPurchased(
      symbol: fields[0] as String,
      shares: (fields[1] as num).toDouble(),
      pricePerShare: (fields[2] as num).toDouble(),
      timestamp: (fields[3] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, StockPurchased obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.symbol)
      ..writeByte(1)
      ..write(obj.shares)
      ..writeByte(2)
      ..write(obj.pricePerShare)
      ..writeByte(3)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockPurchasedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class StockSoldAdapter extends TypeAdapter<StockSold> {
  @override
  final typeId = 10;

  @override
  StockSold read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StockSold(
      symbol: fields[0] as String,
      shares: (fields[1] as num).toDouble(),
      pricePerShare: (fields[2] as num).toDouble(),
      timestamp: (fields[3] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, StockSold obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.symbol)
      ..writeByte(1)
      ..write(obj.shares)
      ..writeByte(2)
      ..write(obj.pricePerShare)
      ..writeByte(3)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockSoldAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CryptoPurchasedAdapter extends TypeAdapter<CryptoPurchased> {
  @override
  final typeId = 11;

  @override
  CryptoPurchased read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CryptoPurchased(
      symbol: fields[0] as String,
      units: (fields[1] as num).toDouble(),
      pricePerUnit: (fields[2] as num).toDouble(),
      fee: (fields[3] as num).toDouble(),
      timestamp: (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, CryptoPurchased obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.symbol)
      ..writeByte(1)
      ..write(obj.units)
      ..writeByte(2)
      ..write(obj.pricePerUnit)
      ..writeByte(3)
      ..write(obj.fee)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CryptoPurchasedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CryptoSoldAdapter extends TypeAdapter<CryptoSold> {
  @override
  final typeId = 12;

  @override
  CryptoSold read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CryptoSold(
      symbol: fields[0] as String,
      units: (fields[1] as num).toDouble(),
      pricePerUnit: (fields[2] as num).toDouble(),
      fee: (fields[3] as num).toDouble(),
      timestamp: (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, CryptoSold obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.symbol)
      ..writeByte(1)
      ..write(obj.units)
      ..writeByte(2)
      ..write(obj.pricePerUnit)
      ..writeByte(3)
      ..write(obj.fee)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CryptoSoldAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BankDepositedAdapter extends TypeAdapter<BankDeposited> {
  @override
  final typeId = 13;

  @override
  BankDeposited read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BankDeposited(
      amount: (fields[0] as num).toDouble(),
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, BankDeposited obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.amount)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankDepositedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BankWithdrawnAdapter extends TypeAdapter<BankWithdrawn> {
  @override
  final typeId = 14;

  @override
  BankWithdrawn read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BankWithdrawn(
      amount: (fields[0] as num).toDouble(),
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, BankWithdrawn obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.amount)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankWithdrawnAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CarPurchasedAdapter extends TypeAdapter<CarPurchased> {
  @override
  final typeId = 15;

  @override
  CarPurchased read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CarPurchased(
      carId: fields[0] as String,
      catalogId: fields[1] as String,
      price: (fields[2] as num).toDouble(),
      loan: fields[3] as Loan?,
      timestamp: (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, CarPurchased obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.carId)
      ..writeByte(1)
      ..write(obj.catalogId)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.loan)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CarPurchasedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CarSoldAdapter extends TypeAdapter<CarSold> {
  @override
  final typeId = 16;

  @override
  CarSold read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CarSold(
      carId: fields[0] as String,
      salePrice: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, CarSold obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.carId)
      ..writeByte(1)
      ..write(obj.salePrice)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CarSoldAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CarMaintenancePaidAdapter extends TypeAdapter<CarMaintenancePaid> {
  @override
  final typeId = 17;

  @override
  CarMaintenancePaid read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CarMaintenancePaid(
      carId: fields[0] as String,
      amount: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, CarMaintenancePaid obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.carId)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CarMaintenancePaidAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyPurchasedAdapter extends TypeAdapter<PropertyPurchased> {
  @override
  final typeId = 18;

  @override
  PropertyPurchased read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyPurchased(
      propertyId: fields[0] as String,
      propertyType: fields[1] as PropertyType,
      price: (fields[2] as num).toDouble(),
      loan: fields[3] as Loan?,
      timestamp: (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PropertyPurchased obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.propertyId)
      ..writeByte(1)
      ..write(obj.propertyType)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.loan)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyPurchasedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertySoldAdapter extends TypeAdapter<PropertySold> {
  @override
  final typeId = 19;

  @override
  PropertySold read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertySold(
      propertyId: fields[0] as String,
      salePrice: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PropertySold obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.propertyId)
      ..writeByte(1)
      ..write(obj.salePrice)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertySoldAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyMaintenancePaidAdapter
    extends TypeAdapter<PropertyMaintenancePaid> {
  @override
  final typeId = 20;

  @override
  PropertyMaintenancePaid read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyMaintenancePaid(
      propertyId: fields[0] as String,
      amount: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PropertyMaintenancePaid obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.propertyId)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyMaintenancePaidAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyRentReceivedAdapter extends TypeAdapter<PropertyRentReceived> {
  @override
  final typeId = 21;

  @override
  PropertyRentReceived read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PropertyRentReceived(
      propertyId: fields[0] as String,
      amount: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PropertyRentReceived obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.propertyId)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyRentReceivedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PspProjectCreatedAdapter extends TypeAdapter<PspProjectCreated> {
  @override
  final typeId = 22;

  @override
  PspProjectCreated read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PspProjectCreated(
      projectName: fields[0] as String,
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PspProjectCreated obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.projectName)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PspProjectCreatedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PspTaskAddedAdapter extends TypeAdapter<PspTaskAdded> {
  @override
  final typeId = 23;

  @override
  PspTaskAdded read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PspTaskAdded(
      title: fields[0] as String,
      estimateHours: (fields[1] as num).toDouble(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PspTaskAdded obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.estimateHours)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PspTaskAddedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PspTimeRecordedAdapter extends TypeAdapter<PspTimeRecorded> {
  @override
  final typeId = 24;

  @override
  PspTimeRecorded read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PspTimeRecorded(
      hours: (fields[0] as num).toDouble(),
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PspTimeRecorded obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.hours)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PspTimeRecordedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PspDefectsRecordedAdapter extends TypeAdapter<PspDefectsRecorded> {
  @override
  final typeId = 25;

  @override
  PspDefectsRecorded read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PspDefectsRecorded(
      defects: (fields[0] as num).toInt(),
      loc: (fields[1] as num).toInt(),
      newDefectRate: (fields[2] as num).toDouble(),
      newQualityScore: (fields[3] as num).toDouble(),
      timestamp: (fields[4] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PspDefectsRecorded obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.defects)
      ..writeByte(1)
      ..write(obj.loc)
      ..writeByte(2)
      ..write(obj.newDefectRate)
      ..writeByte(3)
      ..write(obj.newQualityScore)
      ..writeByte(4)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PspDefectsRecordedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PspConsultingPaidAdapter extends TypeAdapter<PspConsultingPaid> {
  @override
  final typeId = 26;

  @override
  PspConsultingPaid read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PspConsultingPaid(
      amount: (fields[0] as num).toDouble(),
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, PspConsultingPaid obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.amount)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PspConsultingPaidAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class YearEndedAdapter extends TypeAdapter<YearEnded> {
  @override
  final typeId = 27;

  @override
  YearEnded read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return YearEnded(
      snapshot: fields[0] as YearSnapshot,
      newAchievements: (fields[1] as List).cast<String>(),
      timestamp: (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, YearEnded obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.snapshot)
      ..writeByte(1)
      ..write(obj.newAchievements)
      ..writeByte(2)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is YearEndedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class GameOverAdapter extends TypeAdapter<GameOver> {
  @override
  final typeId = 28;

  @override
  GameOver read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GameOver(
      reason: fields[0] as String,
      timestamp: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, GameOver obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.reason)
      ..writeByte(1)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameOverAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LoanAdapter extends TypeAdapter<Loan> {
  @override
  final typeId = 29;

  @override
  Loan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Loan(
      id: fields[0] as String,
      kind: fields[1] as LoanKind,
      balance: (fields[2] as num).toDouble(),
      annualRate: (fields[3] as num).toDouble(),
      termMonths: (fields[4] as num).toInt(),
      monthlyPayment: (fields[5] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, Loan obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.kind)
      ..writeByte(2)
      ..write(obj.balance)
      ..writeByte(3)
      ..write(obj.annualRate)
      ..writeByte(4)
      ..write(obj.termMonths)
      ..writeByte(5)
      ..write(obj.monthlyPayment);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LoanKindAdapter extends TypeAdapter<LoanKind> {
  @override
  final typeId = 30;

  @override
  LoanKind read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LoanKind.student;
      case 1:
        return LoanKind.car;
      case 2:
        return LoanKind.mortgage;
      default:
        return LoanKind.student;
    }
  }

  @override
  void write(BinaryWriter writer, LoanKind obj) {
    switch (obj) {
      case LoanKind.student:
        writer.writeByte(0);
      case LoanKind.car:
        writer.writeByte(1);
      case LoanKind.mortgage:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LoanKindAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class YearMonthAdapter extends TypeAdapter<YearMonth> {
  @override
  final typeId = 31;

  @override
  YearMonth read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return YearMonth(
      year: (fields[0] as num).toInt(),
      month: (fields[1] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, YearMonth obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.year)
      ..writeByte(1)
      ..write(obj.month);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is YearMonthAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class YearSnapshotAdapter extends TypeAdapter<YearSnapshot> {
  @override
  final typeId = 32;

  @override
  YearSnapshot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return YearSnapshot(
      year: (fields[0] as num).toInt(),
      netWorth: (fields[1] as num).toDouble(),
      cash: (fields[2] as num).toDouble(),
      happiness: (fields[3] as num).toInt(),
      grossAnnual: (fields[4] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, YearSnapshot obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.year)
      ..writeByte(1)
      ..write(obj.netWorth)
      ..writeByte(2)
      ..write(obj.cash)
      ..writeByte(3)
      ..write(obj.happiness)
      ..writeByte(4)
      ..write(obj.grossAnnual);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is YearSnapshotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PropertyTypeAdapter extends TypeAdapter<PropertyType> {
  @override
  final typeId = 33;

  @override
  PropertyType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PropertyType.condo;
      case 1:
        return PropertyType.sf;
      case 2:
        return PropertyType.luxury;
      default:
        return PropertyType.condo;
    }
  }

  @override
  void write(BinaryWriter writer, PropertyType obj) {
    switch (obj) {
      case PropertyType.condo:
        writer.writeByte(0);
      case PropertyType.sf:
        writer.writeByte(1);
      case PropertyType.luxury:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PropertyTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
