import { For, createSignal, createMemo, Show } from 'solid-js';
import { gameState, dispatch } from '../store/game-store';
import { listStocks } from '../domain/data';
import { stockPrice } from '../domain/pricing';
import { money } from '../lib/format';
import type { StockData } from '../domain/types';

interface Props {
  onClose: () => void;
}

export function StockBrowserModal(props: Props) {
  const [shares, setShares] = createSignal<Record<string, number>>({});
  const s = () => gameState();
  const grouped = createMemo(() => {
    const m = new Map<string, Array<{ symbol: string; data: StockData }>>();
    for (const item of listStocks()) {
      const list = m.get(item.data.sector) ?? [];
      list.push(item);
      m.set(item.data.sector, list);
    }
    return [...m.entries()];
  });

  return (
    <div class="modal-backdrop" onClick={e => { if (e.target === e.currentTarget) props.onClose(); }}>
      <div class="modal-card wide">
        <div style={{ padding: '1rem 1.25rem', display: 'flex', 'justify-content': 'space-between', 'align-items': 'center', 'border-bottom': '1px solid var(--border)' }}>
          <h2 style={{ margin: 0, 'font-size': '1.15rem' }}>Buy stocks</h2>
          <button class="ghost" onClick={props.onClose} aria-label="Close">✕</button>
        </div>
        <div style={{ padding: '0.75rem 1.25rem', 'overflow-y': 'auto', 'max-height': '70vh' }}>
          <div style={{ 'font-size': '0.85rem', color: 'var(--text-muted)', 'margin-bottom': '0.5rem' }}>
            Prices for {s().currentYear}-{String(s().currentMonth).padStart(2, '0')} · Cash {money(s().portfolio.cash)}
          </div>
          <div class="stock-list">
            <For each={grouped()}>
              {([sector, list]) => (
                <>
                  <div class="stock-sector">{sector}</div>
                  <For each={list}>
                    {({ symbol, data }) => {
                      const price = () => stockPrice(symbol, s().currentYear, s().currentMonth);
                      const owned = () => s().portfolio.stocks[symbol] ?? 0;
                      return (
                        <div class="stock-row">
                          <div class="sym">{symbol}</div>
                          <div class="nm">{data.name}</div>
                          <div class="px">${price().toFixed(2)}</div>
                          <input
                            type="number"
                            min="1"
                            value={shares()[symbol] ?? 1}
                            onInput={e => setShares(prev => ({ ...prev, [symbol]: Number(e.currentTarget.value) }))}
                          />
                          <div style={{ display: 'flex', gap: '0.25rem' }}>
                            <button onClick={() => dispatch({ type: 'BuyStock', symbol, shares: shares()[symbol] ?? 1 })}>
                              Buy
                            </button>
                            <Show when={owned() > 0}>
                              <button class="danger" onClick={() => dispatch({ type: 'SellStock', symbol, shares: Math.min(shares()[symbol] ?? 1, owned()) })}>
                                Sell
                              </button>
                            </Show>
                          </div>
                        </div>
                      );
                    }}
                  </For>
                </>
              )}
            </For>
          </div>
        </div>
      </div>
    </div>
  );
}
