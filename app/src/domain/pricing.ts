import { stocks, cryptos } from './data';

// Deterministic monthly price derived from (base, trend, year, month) plus
// hard-coded crash multipliers. Replacing the legacy Math.random-driven
// monthly volatility makes prices reproducible across replays and sessions.
// Spec §5.2 calls for Alpha Vantage data; this approximation keeps the
// shape (growth + crash dips) without external dependencies.

const FIRST_YEAR = 2000;

function monthOffset(year: number, month: number, fromYear: number = FIRST_YEAR): number {
  return (year - fromYear) * 12 + (month - 1);
}

function crashMultiplier(year: number, month: number): number {
  if (year === 2000 && month >= 3 && month <= 10) return 0.85; // dot-com
  if (year === 2008 && month >= 9 && month <= 12) return 0.75; // financial crisis
  if (year === 2020 && month >= 2 && month <= 4) return 0.80; // covid
  return 1.0;
}

export function stockPrice(symbol: string, year: number, month: number): number {
  const data = stocks[symbol];
  if (!data) return 0;
  const offset = monthOffset(year, month);
  const grown = data.base * Math.pow(1 + data.trend / 12, offset);
  return Math.max(0.01, grown * crashMultiplier(year, month));
}

export function cryptoPrice(symbol: string, year: number, month: number): number {
  const data = cryptos[symbol];
  if (!data) return 0;
  if (year < data.startYear) return 0; // not yet available
  const offset = monthOffset(year, month, data.startYear);
  const grown = data.base * Math.pow(1 + data.trend / 12, offset);
  return Math.max(0.001, grown * crashMultiplier(year, month));
}

export const CRYPTO_FEE_RATE = 0.005; // spec §5.2

// Asset appreciation/depreciation: deterministic monthly rates.
// Cars depreciate ~12%/yr; properties appreciate ~3.5%/yr long-term.
const CAR_DEPRECIATION_PER_MONTH = 0.01;
const PROPERTY_APPRECIATION_PER_MONTH = 0.003;

export function carCurrentValue(purchasePrice: number, monthsOwned: number): number {
  return purchasePrice * Math.pow(1 - CAR_DEPRECIATION_PER_MONTH, monthsOwned);
}

export function propertyCurrentValue(purchasePrice: number, monthsOwned: number): number {
  return purchasePrice * Math.pow(1 + PROPERTY_APPRECIATION_PER_MONTH, monthsOwned);
}

export function monthsBetween(
  fromYear: number, fromMonth: number,
  toYear: number, toMonth: number,
): number {
  return (toYear - fromYear) * 12 + (toMonth - fromMonth);
}
