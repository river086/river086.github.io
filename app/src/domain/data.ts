import professionsJson from '../data/professions.json';
import eventsJson from '../data/events.json';
import stocksJson from '../data/stocks.json';
import cryptoJson from '../data/crypto.json';
import carsJson from '../data/cars.json';
import propertiesJson from '../data/properties.json';
import type {
  ProfessionData, EventCard, StockData, CryptoData, CarData, PropertyData,
  ProfessionId, PropertyType,
} from './types';

// JSON imports come in widened — TS infers number[] instead of
// [number, number] for tuple-like arrays. We hand-author the JSON so the
// shape is known; cast through `unknown` to assert the precise type once
// at this boundary. The rest of the codebase sees domain types only.
export const professions = professionsJson as unknown as Record<ProfessionId, ProfessionData>;
export const events = eventsJson as unknown as EventCard[];
export const stocks = stocksJson as unknown as Record<string, StockData>;
export const cryptos = cryptoJson as unknown as Record<string, CryptoData>;
export const cars = carsJson as unknown as Record<string, CarData>;
export const realEstate = propertiesJson as unknown as Record<PropertyType, PropertyData>;

export function getProfession(id: ProfessionId): ProfessionData | undefined {
  return professions[id];
}

export function listProfessions(): Array<{ id: ProfessionId; data: ProfessionData }> {
  return Object.entries(professions).map(([id, data]) => ({ id, data }));
}

export function listCars(year: number): Array<{ id: string; data: CarData }> {
  return Object.entries(cars)
    .filter(([, c]) => (c.startYear ?? 0) <= year)
    .map(([id, data]) => ({ id, data }));
}

export function listStocks(): Array<{ symbol: string; data: StockData }> {
  return Object.entries(stocks).map(([symbol, data]) => ({ symbol, data }));
}

export function listCryptos(year: number): Array<{ symbol: string; data: CryptoData }> {
  return Object.entries(cryptos)
    .filter(([, c]) => c.startYear <= year)
    .map(([symbol, data]) => ({ symbol, data }));
}
