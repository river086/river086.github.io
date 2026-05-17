import { Show, For, createSignal } from 'solid-js';
import {
  gameState, netWorth, totalEvents, stockValue, cryptoValue,
  carValue, propertyValue, totalLoans, dispatch, resetGame,
} from './store/game-store';
import { listProfessions, listStocks, listCryptos, cars, realEstate } from './domain/data';
import { stockPrice, cryptoPrice, carCurrentValue, propertyCurrentValue, monthsBetween } from './domain/pricing';
import type { LogEntry, PropertyType } from './domain/types';

export default function App() {
  return (
    <main style={{ 'font-family': 'system-ui, sans-serif', padding: '1rem', 'max-width': '1100px', margin: '0 auto' }}>
      <h1>SimLifeGame v2</h1>
      <Show when={gameState().professionId} fallback={<ProfessionSelector />}>
        <Show when={gameState().gameOver}>
          {go => (
            <div style={{ padding: '1rem', background: '#fee', border: '1px solid #c00', 'border-radius': '6px', 'margin-bottom': '1rem' }}>
              <strong>Game Over.</strong> {go().reason}{' '}
              <button onClick={() => { void resetGame(); }}>Start Over</button>
            </div>
          )}
        </Show>
        <StatusBar />
        <ActionBar />
        <div style={{ display: 'grid', 'grid-template-columns': '1fr 1fr', gap: '1rem', 'margin-top': '1rem' }}>
          <Bank />
          <Loans />
          <Investments />
          <Assets />
        </div>
        <RecentLog />
        <p style={{ 'margin-top': '1rem', color: '#666', 'font-size': '0.85rem' }}>
          {totalEvents()} events in log — refresh the page to verify replay works
        </p>
      </Show>
    </main>
  );
}

function ProfessionSelector() {
  const items = listProfessions();
  return (
    <section>
      <h2 style={{ 'margin-bottom': '0.5rem' }}>Pick a profession</h2>
      <p style={{ color: '#666', 'margin-bottom': '1rem' }}>
        Age 24, $500 starting cash. Salary randomized within range; student loan auto-created if applicable.
      </p>
      <div style={{ display: 'grid', 'grid-template-columns': 'repeat(auto-fill, minmax(240px, 1fr))', gap: '0.75rem' }}>
        <For each={items}>
          {({ id, data }) => (
            <button
              onClick={() => dispatch({ type: 'StartGame', profession: id })}
              style={{
                'text-align': 'left', padding: '0.75rem',
                border: '1px solid #ccc', 'border-radius': '6px',
                background: data.usesPsp ? 'linear-gradient(135deg, #e8eaff 0%, #f0e8ff 100%)' : '#f9f9f9',
                cursor: 'pointer',
              }}
            >
              <div style={{ 'font-weight': 'bold' }}>{data.title}</div>
              <div style={{ 'font-size': '0.85rem', color: '#555', 'margin-top': '0.25rem' }}>
                ${data.salaryRange[0].toLocaleString()}–${data.salaryRange[1].toLocaleString()} · {Math.round(data.raise * 100)}% raise/yr
              </div>
              {data.studentLoan.principal > 0 && (
                <div style={{ 'font-size': '0.8rem', color: '#a33', 'margin-top': '0.25rem' }}>
                  ${data.studentLoan.principal.toLocaleString()} loan @ {Math.round(data.studentLoan.annualRate * 100)}%
                </div>
              )}
            </button>
          )}
        </For>
      </div>
    </section>
  );
}

function StatusBar() {
  const s = () => gameState();
  return (
    <section style={{
      display: 'grid',
      'grid-template-columns': 'repeat(auto-fit, minmax(140px, 1fr))',
      gap: '0.5rem',
      'margin-bottom': '1rem',
    }}>
      <StatCard label="Date" value={`${s().currentYear}-${String(s().currentMonth).padStart(2, '0')}`} sub={`age ${s().ageYears}`} />
      <StatCard label="Cash" value={`$${s().portfolio.cash.toFixed(0)}`}
        sub={s().negativeCashStreak > 0 ? `streak ${s().negativeCashStreak}/6` : `bank $${s().portfolio.bank.toFixed(0)}`}
        cashWarn={s().portfolio.cash < 0} />
      <StatCard label="Salary" value={`$${s().grossAnnual.toLocaleString()}`} sub={`fixed: $${s().fixedCosts}/mo`} />
      <StatCard label="Happiness" value={`${s().happiness}`} sub="0–1000" />
      <StatCard label="Net Worth" value={`$${netWorth().toFixed(0)}`}
        sub={`loans: $${totalLoans().toFixed(0)}`} />
    </section>
  );
}

function StatCard(props: { label: string; value: string; sub?: string; cashWarn?: boolean }) {
  return (
    <div style={{
      background: props.cashWarn ? '#fee' : '#f5f5f7',
      padding: '0.6rem 0.75rem', 'border-radius': '6px',
      border: props.cashWarn ? '1px solid #c33' : 'none',
    }}>
      <div style={{ 'font-size': '0.7rem', color: '#666', 'text-transform': 'uppercase' }}>{props.label}</div>
      <div style={{ 'font-size': '1.2rem', 'font-weight': 'bold' }}>{props.value}</div>
      {props.sub && <div style={{ 'font-size': '0.7rem', color: '#888' }}>{props.sub}</div>}
    </div>
  );
}

function ActionBar() {
  const disabled = () => !!gameState().gameOver;
  return (
    <div style={{ display: 'flex', gap: '0.5rem', 'flex-wrap': 'wrap' }}>
      <button onClick={() => dispatch({ type: 'AdvanceMonth' })} disabled={disabled()}>
        End Turn
      </button>
      <button onClick={() => { void resetGame(); }} style={{ 'margin-left': 'auto' }}>
        Reset
      </button>
    </div>
  );
}

function Bank() {
  const [amount, setAmount] = createSignal(500);
  const disabled = () => !!gameState().gameOver;
  return (
    <Panel title="Bank">
      <div>Cash: ${gameState().portfolio.cash.toFixed(0)} · Bank: ${gameState().portfolio.bank.toFixed(0)}</div>
      <div style={{ display: 'flex', gap: '0.5rem', 'margin-top': '0.5rem' }}>
        <input type="number" min="1" value={amount()} onInput={e => setAmount(Number(e.currentTarget.value))} style={{ width: '6rem' }} />
        <button onClick={() => dispatch({ type: 'Deposit', amount: amount() })} disabled={disabled()}>Deposit</button>
        <button onClick={() => dispatch({ type: 'Withdraw', amount: amount() })} disabled={disabled()}>Withdraw</button>
      </div>
    </Panel>
  );
}

function Loans() {
  return (
    <Panel title="Loans">
      <Show when={gameState().loans.length > 0} fallback={<div style={{ color: '#888' }}>No active loans.</div>}>
        <For each={gameState().loans}>
          {loan => (
            <div style={{ display: 'flex', 'justify-content': 'space-between', 'align-items': 'center', padding: '0.25rem 0', 'border-bottom': '1px solid #eee' }}>
              <div>
                <div style={{ 'font-weight': 'bold' }}>{loan.kind} ({loan.id})</div>
                <div style={{ 'font-size': '0.8rem', color: '#666' }}>
                  ${loan.balance.toFixed(0)} balance · ${loan.monthlyPayment.toFixed(0)}/mo @ {(loan.annualRate * 100).toFixed(1)}%
                </div>
              </div>
              <button onClick={() => dispatch({ type: 'PayLoanExtra', loanId: loan.id, amount: 1000 })}>
                +$1000
              </button>
            </div>
          )}
        </For>
      </Show>
    </Panel>
  );
}

function Investments() {
  const s = () => gameState();
  const [stockSymbol, setStockSymbol] = createSignal('AAPL');
  const [stockShares, setStockShares] = createSignal(1);
  const [cryptoSymbol, setCryptoSymbol] = createSignal('BTC');
  const [cryptoUnits, setCryptoUnits] = createSignal(0.01);
  const disabled = () => !!s().gameOver;

  return (
    <Panel title={`Investments (stocks $${stockValue().toFixed(0)}, crypto $${cryptoValue().toFixed(0)})`}>
      <div style={{ 'margin-bottom': '0.5rem' }}>
        <div style={{ 'font-size': '0.85rem', color: '#666', 'margin-bottom': '0.25rem' }}>Stocks</div>
        <div style={{ display: 'flex', gap: '0.25rem', 'flex-wrap': 'wrap', 'align-items': 'center' }}>
          <select value={stockSymbol()} onInput={e => setStockSymbol(e.currentTarget.value)}>
            <For each={listStocks().slice(0, 12)}>
              {({ symbol }) => <option value={symbol}>{symbol} (${stockPrice(symbol, s().currentYear, s().currentMonth).toFixed(2)})</option>}
            </For>
          </select>
          <input type="number" min="1" value={stockShares()} onInput={e => setStockShares(Number(e.currentTarget.value))} style={{ width: '4rem' }} />
          <button onClick={() => dispatch({ type: 'BuyStock', symbol: stockSymbol(), shares: stockShares() })} disabled={disabled()}>Buy</button>
          <button onClick={() => dispatch({ type: 'SellStock', symbol: stockSymbol(), shares: stockShares() })} disabled={disabled()}>Sell</button>
        </div>
        <For each={Object.entries(s().portfolio.stocks)}>
          {([sym, shares]) => (
            <div style={{ 'font-size': '0.8rem', color: '#444' }}>
              {sym}: {shares} sh @ ${stockPrice(sym, s().currentYear, s().currentMonth).toFixed(2)} = ${(shares * stockPrice(sym, s().currentYear, s().currentMonth)).toFixed(0)}
            </div>
          )}
        </For>
      </div>
      <div>
        <div style={{ 'font-size': '0.85rem', color: '#666', 'margin-bottom': '0.25rem' }}>Crypto</div>
        <Show when={listCryptos(s().currentYear).length > 0} fallback={<div style={{ color: '#888', 'font-size': '0.8rem' }}>BTC not yet available (starts 2009).</div>}>
          <div style={{ display: 'flex', gap: '0.25rem', 'flex-wrap': 'wrap', 'align-items': 'center' }}>
            <select value={cryptoSymbol()} onInput={e => setCryptoSymbol(e.currentTarget.value)}>
              <For each={listCryptos(s().currentYear)}>
                {({ symbol }) => <option value={symbol}>{symbol} (${cryptoPrice(symbol, s().currentYear, s().currentMonth).toFixed(2)})</option>}
              </For>
            </select>
            <input type="number" min="0.001" step="0.01" value={cryptoUnits()} onInput={e => setCryptoUnits(Number(e.currentTarget.value))} style={{ width: '5rem' }} />
            <button onClick={() => dispatch({ type: 'BuyCrypto', symbol: cryptoSymbol(), units: cryptoUnits() })} disabled={disabled()}>Buy</button>
            <button onClick={() => dispatch({ type: 'SellCrypto', symbol: cryptoSymbol(), units: cryptoUnits() })} disabled={disabled()}>Sell</button>
          </div>
        </Show>
        <For each={Object.entries(s().portfolio.crypto)}>
          {([sym, units]) => (
            <div style={{ 'font-size': '0.8rem', color: '#444' }}>
              {sym}: {units.toFixed(4)} units @ ${cryptoPrice(sym, s().currentYear, s().currentMonth).toFixed(2)} = ${(units * cryptoPrice(sym, s().currentYear, s().currentMonth)).toFixed(0)}
            </div>
          )}
        </For>
      </div>
    </Panel>
  );
}

function Assets() {
  const s = () => gameState();
  const disabled = () => !!s().gameOver;
  return (
    <Panel title={`Assets (cars $${carValue().toFixed(0)}, real estate $${propertyValue().toFixed(0)})`}>
      <div style={{ 'margin-bottom': '0.5rem' }}>
        <div style={{ 'font-size': '0.85rem', color: '#666', 'margin-bottom': '0.25rem' }}>Cars</div>
        <div style={{ display: 'flex', gap: '0.25rem', 'flex-wrap': 'wrap' }}>
          <For each={Object.entries(cars).slice(0, 3)}>
            {([id, data]) => (
              <button onClick={() => dispatch({ type: 'BuyCar', catalogId: id, financed: false })} disabled={disabled()}
                style={{ 'font-size': '0.75rem', padding: '0.2rem 0.4rem' }}>
                {data.name} (${data.price})
              </button>
            )}
          </For>
        </div>
        <For each={s().cars}>
          {car => {
            const months = monthsBetween(car.purchasedAt.year, car.purchasedAt.month, s().currentYear, s().currentMonth);
            const value = carCurrentValue(car.purchasePrice, months);
            return (
              <div style={{ display: 'flex', 'justify-content': 'space-between', 'font-size': '0.8rem', padding: '0.2rem 0' }}>
                <span>{cars[car.catalogId]?.name ?? car.catalogId} (owned {months}mo) — ${value.toFixed(0)}</span>
                <button onClick={() => dispatch({ type: 'SellCar', carId: car.id })}>Sell</button>
              </div>
            );
          }}
        </For>
      </div>
      <div>
        <div style={{ 'font-size': '0.85rem', color: '#666', 'margin-bottom': '0.25rem' }}>Real estate</div>
        <div style={{ display: 'flex', gap: '0.25rem', 'flex-wrap': 'wrap' }}>
          <For each={Object.entries(realEstate) as Array<[PropertyType, typeof realEstate[PropertyType]]>}>
            {([type, data]) => (
              <button onClick={() => dispatch({ type: 'BuyProperty', propertyType: type, financed: true })} disabled={disabled()}
                style={{ 'font-size': '0.75rem', padding: '0.2rem 0.4rem' }}>
                {data.name} (mortgage 20% down)
              </button>
            )}
          </For>
        </div>
        <For each={s().properties}>
          {property => {
            const months = monthsBetween(property.purchasedAt.year, property.purchasedAt.month, s().currentYear, s().currentMonth);
            const value = propertyCurrentValue(property.purchasePrice, months);
            return (
              <div style={{ display: 'flex', 'justify-content': 'space-between', 'font-size': '0.8rem', padding: '0.2rem 0' }}>
                <span>{realEstate[property.type].name} (owned {months}mo) — ${value.toFixed(0)}</span>
                <button onClick={() => dispatch({ type: 'SellProperty', propertyId: property.id })}>Sell</button>
              </div>
            );
          }}
        </For>
      </div>
    </Panel>
  );
}

function Panel(props: { title: string; children: any }) {
  return (
    <section style={{ padding: '0.75rem', border: '1px solid #ddd', 'border-radius': '6px' }}>
      <h3 style={{ 'margin-top': 0, 'margin-bottom': '0.5rem', 'font-size': '0.95rem' }}>{props.title}</h3>
      {props.children}
    </section>
  );
}

function RecentLog() {
  return (
    <section style={{ 'margin-top': '1rem' }}>
      <h3 style={{ 'margin-bottom': '0.5rem', 'font-size': '0.9rem', color: '#666', 'text-transform': 'uppercase' }}>Recent</h3>
      <ul style={{ 'list-style': 'none', padding: 0, margin: 0, 'max-height': '300px', overflow: 'auto', 'font-size': '0.85rem' }}>
        <For each={gameState().recentLog} fallback={<li style={{ color: '#888' }}>No activity yet.</li>}>
          {entry => <li style={logEntryStyle(entry)}>{entry.text}</li>}
        </For>
      </ul>
    </section>
  );
}

function logEntryStyle(entry: LogEntry): Record<string, string> {
  const color = {
    info: '#333',
    income: '#080',
    expense: '#a33',
    warning: '#c80',
    event: '#558',
    gameover: '#c00',
  }[entry.kind];
  return { padding: '0.25rem 0', 'border-bottom': '1px solid #eee', color };
}
