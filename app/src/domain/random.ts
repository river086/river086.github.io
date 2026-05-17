// Random utilities used by command handlers.
// Reducer must stay deterministic — never call these inside reduce().
// Command handlers roll the dice once and bake the result into the
// event so replay produces identical state.

export function randomBetween(min: number, max: number): number {
  return min + Math.random() * (max - min);
}

export function randomInt(min: number, max: number): number {
  return Math.floor(randomBetween(min, max + 1));
}
