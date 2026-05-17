export function money(n: number, opts: { sign?: boolean; round?: boolean } = {}): string {
  const rounded = opts.round === false ? n : Math.round(n);
  const abs = Math.abs(rounded);
  const sign = rounded < 0 ? '-' : opts.sign ? '+' : '';
  return `${sign}$${abs.toLocaleString()}`;
}

export function moneyShort(n: number): string {
  const abs = Math.abs(n);
  const sign = n < 0 ? '-' : '';
  if (abs >= 1_000_000) return `${sign}$${(abs / 1_000_000).toFixed(1)}M`;
  if (abs >= 10_000) return `${sign}$${Math.round(abs / 1000)}K`;
  if (abs >= 1_000) return `${sign}$${(abs / 1000).toFixed(1)}K`;
  return `${sign}$${Math.round(abs)}`;
}

const MONTH_NAMES = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
export function monthLabel(year: number, month: number): string {
  return `${MONTH_NAMES[month - 1]} ${year}`;
}

export function pct(n: number): string {
  return `${(n * 100).toFixed(1)}%`;
}
