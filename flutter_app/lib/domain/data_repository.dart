import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models/data_tables.dart';
import 'models/property_holding.dart' show PropertyType;

// Loads the six hand-authored JSON data tables once at startup, mirroring
// the TS original's `import professionsJson from '../data/professions.json'`
// module-level load. Call DataRepository.load() before first use (main()
// does this before opening the event store; tests call it in setUp()).
class DataRepository {
  DataRepository._();

  static Map<String, ProfessionData>? _professions;
  static List<EventCard>? _events;
  static Map<String, StockData>? _stocks;
  static Map<String, CryptoData>? _cryptos;
  static Map<String, CarData>? _cars;
  static Map<PropertyType, PropertyData>? _properties;

  static Future<void> load() async {
    final professionsJson = jsonDecode(await rootBundle.loadString('assets/data/professions.json'))
        as Map<String, dynamic>;
    _professions = professionsJson.map(
      (id, data) => MapEntry(id, ProfessionData.fromJson(data as Map<String, dynamic>)),
    );

    final eventsJson = jsonDecode(await rootBundle.loadString('assets/data/events.json')) as List<dynamic>;
    _events = eventsJson.map((e) => EventCard.fromJson(e as Map<String, dynamic>)).toList();

    final stocksJson = jsonDecode(await rootBundle.loadString('assets/data/stocks.json')) as Map<String, dynamic>;
    _stocks = stocksJson.map(
      (symbol, data) => MapEntry(symbol, StockData.fromJson(data as Map<String, dynamic>)),
    );

    final cryptoJson = jsonDecode(await rootBundle.loadString('assets/data/crypto.json')) as Map<String, dynamic>;
    _cryptos = cryptoJson.map(
      (symbol, data) => MapEntry(symbol, CryptoData.fromJson(data as Map<String, dynamic>)),
    );

    final carsJson = jsonDecode(await rootBundle.loadString('assets/data/cars.json')) as Map<String, dynamic>;
    _cars = carsJson.map(
      (id, data) => MapEntry(id, CarData.fromJson(data as Map<String, dynamic>)),
    );

    final propertiesJson =
        jsonDecode(await rootBundle.loadString('assets/data/properties.json')) as Map<String, dynamic>;
    _properties = propertiesJson.map(
      (type, data) => MapEntry(_propertyTypeFromId(type), PropertyData.fromJson(data as Map<String, dynamic>)),
    );
  }

  static PropertyType _propertyTypeFromId(String id) =>
      PropertyType.values.firstWhere((t) => t.name == id);

  static Map<String, ProfessionData> get professions =>
      _professions ?? (throw StateError('DataRepository.load() has not completed'));
  static List<EventCard> get events => _events ?? (throw StateError('DataRepository.load() has not completed'));
  static Map<String, StockData> get stocks => _stocks ?? (throw StateError('DataRepository.load() has not completed'));
  static Map<String, CryptoData> get cryptos =>
      _cryptos ?? (throw StateError('DataRepository.load() has not completed'));
  static Map<String, CarData> get cars => _cars ?? (throw StateError('DataRepository.load() has not completed'));
  static Map<PropertyType, PropertyData> get properties =>
      _properties ?? (throw StateError('DataRepository.load() has not completed'));

  static ProfessionData? getProfession(String id) => professions[id];

  static List<({String id, ProfessionData data})> listProfessions() =>
      professions.entries.map((e) => (id: e.key, data: e.value)).toList();

  static List<({String id, CarData data})> listCars(int year) => cars.entries
      .where((e) => (e.value.startYear ?? 0) <= year)
      .map((e) => (id: e.key, data: e.value))
      .toList();

  static List<({String symbol, StockData data})> listStocks() =>
      stocks.entries.map((e) => (symbol: e.key, data: e.value)).toList();

  static List<({String symbol, CryptoData data})> listCryptos(int year) => cryptos.entries
      .where((e) => e.value.startYear <= year)
      .map((e) => (symbol: e.key, data: e.value))
      .toList();
}
