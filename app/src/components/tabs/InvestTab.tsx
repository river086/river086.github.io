import { For, Show, createSignal } from 'solid-js';
import { gameState, dispatch, stockValue, cryptoValue } from '../../store/game-store';
import { listCryptos } from '../../domain/data';
import { stockPrice, cryptoPrice } from '../../domain/pricing';
import { money } from '../../lib/format';
import { StockBrowserModal } from '../StockBrowserModal';

export function InvestTab() {
  const s = () => gameState();
  const [showBrowser, setShowBrowser] = createSignal(false);
  const [cSymbol, setCSymbol] = createSignal('BTC');
  const [cUnits, setCUnits] = createSignal(0.01);
  const disabled = () => !!s().gameOver;

  return (
    <div>
      <section class="card">
        <h3>Stocks · {money(stockValue())}</h3>
        <button class="primary" onClick={() => setShowBrowser(true)} disabled={disabled()}>
          Browse 50 stocks
        </button>
        <Show when={Object.keys(s().portfolio.stocks).length > 0} fallback={<div class="row" style={{ 'margin-top': '0.5rem' }}><span class="empty">No holdings yet.</span></div>}>
          <div style={{ 'margin-top': '0.5rem' }}>
            <For each={Object.entries(s().portfolio.stocks)}>
              {([sym, shares]) => {
                const price = () => stockPrice(sym, s().currentYear, s().currentMonth);
                return (
                  <div class="row">
                    <span>
                      <strong>{sym}</strong>
                      <div class="meta">{shares} sh × ${price().toFixed(2)} = {money(shares * price())}</div>
                    </span>
                    <button onClick={() => dispatch({ type: 'SellStock', symbol: sym, shares })}>Sell all</button>
                  </div>
                );
              }}
            </For>
          </div>
        </Show>
      </section>

      <section class="card">
        <h3>Crypto · {money(cryptoValue())}</h3>
        <Show when={listCryptos(s().currentYear).length > 0} fallback={<div class="row"><span class="empty">Not yet available — BTC launches in 2009.</span></div>}>
          <div style={{ display: 'flex', gap: '0.4rem', 'align-items': 'center', 'flex-wrap': 'wrap' }}>
            <select value={cSymbol()} onInput={e => setCSymbol(e.currentTarget.value)}>
              <For each={listCryptos(s().currentYear)}>
                {({ symbol }) => <option value={symbol}>{symbol} · ${cryptoPrice(symbol, s().currentYear, s().currentMonth).toFixed(2)}</option>}
              </For>
            </select>
            <input type="number" min="0.001" step="0.01" value={cUnits()} onInput={e => setCUnits(Number(e.currentTarget.value))} style={{ width: '6rem' }} />
            <button onClick={() => dispatch({ type: 'BuyCrypto', symbol: cSymbol(), units: cUnits() })} disabled={disabled()}>Buy</button>
            <button onClick={() => dispatch({ type: 'SellCrypto', symbol: cSymbol(), units: cUnits() })} disabled={disabled()}>Sell</button>
          </div>
          <div class="meta" style={{ 'margin-top': '0.4rem' }}>0.5% fee on buy/sell.</div>
        </Show>
        <Show when={Object.keys(s().portfolio.crypto).length > 0}>
          <div style={{ 'margin-top': '0.5rem' }}>
            <For each={Object.entries(s().portfolio.crypto)}>
              {([sym, units]) => {
                const price = () => cryptoPrice(sym, s().currentYear, s().currentMonth);
                return (
                  <div class="row">
                    <span>
                      <strong>{sym}</strong>
                      <div class="meta">{units.toFixed(4)} × ${price().toFixed(2)} = {money(units * price())}</div>
                    </span>
                  </div>
                );
              }}
            </For>
          </div>
        </Show>
      </section>

      <Show when={showBrowser()}>
        <StockBrowserModal onClose={() => setShowBrowser(false)} />
      </Show>
    </div>
  );
}
