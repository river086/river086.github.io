import professionsJson from '../data/professions.json';
import eventsJson from '../data/events.json';
import stocksJson from '../data/stocks.json';
import cryptoJson from '../data/crypto.json';
import type { ProfessionData, EventCard, StockData, CryptoData, ProfessionId } from './types';

// JSON imports come in widened — TS infers number[] instead of
// [number, number] for tuple-like arrays. We hand-author the JSON so the
// shape is known; cast through `unknown` to assert the precise type once
// at this boundary. The rest of the codebase sees domain types only.
export const professions = professionsJson as unknown as Record<ProfessionId, ProfessionData>;
export const events = eventsJson as unknown as EventCard[];
export const stocks = stocksJson as unknown as Record<string, StockData>;
export const cryptos = cryptoJson as unknown as Record<string, CryptoData>;

export function getProfession(id: ProfessionId): ProfessionData | undefined {
  return professions[id];
}

export function listProfessions(): Array<{ id: ProfessionId; data: ProfessionData }> {
  return Object.entries(professions).map(([id, data]) => ({ id, data }));
}
