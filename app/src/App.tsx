import { Show, For, createSignal, type JSX } from 'solid-js';
import {
  gameState, netWorth, totalEvents, stockValue, cryptoValue,
  carValue, propertyValue, totalLoans, dispatch, resetGame,
} from './store/game-store';
import { listProfessions, listStocks, listCryptos, cars, realEstate, stocks } from './domain/data';
import { stockPrice, cryptoPrice, carCurrentValue, propertyCurrentValue, monthsBetween } from './domain/pricing';
import type { LogEntry, PropertyType, StockData } from './domain/types';

export default function App() {
  return (
    <div class="app-shell">
      <Header />
      <Show when={gameState().professionId} fallback={<ProfessionSelector />}>
        <Show when={gameState().gameOver}>
          {go => (
            <div class="gameover-banner">
              <strong>Game Over.</strong> {go().reason}
              <button class="primary" onClick={() => { void resetGame(); }}>Start Over</button>
            </div>
          )}
        </Show>
        <StatusBar />
        <ActionBar />
        <div class="grid-2">
          <Bank />
          <Loans />
          <Investments />
          <Assets />
        </div>
        <Show when={gameState().pspSystem}>
          <PspPanel />
        </Show>
        <RecentLog />
        <p class="footer-note">{totalEvents()} events in log · refresh to verify replay</p>
      </Show>
    </div>
  );
}

function Header() {
  const s = () => gameState();
  return (
    <header class="app-header">
      <div>
        <h1>SimLifeGame</h1>
        <div class="subtitle">25 years in 30 minutes · event-sourced rewrite</div>
      </div>
      <Show when={s().professionId}>
        <div style={{ 'text-align': 'right' }}>
          <div style={{ 'font-size': '1.4rem', 'font-weight': 700 }}>
            {s().currentYear}-{String(s().currentMonth).padStart(2, '0')}
          </div>
          <div class="subtitle">age {s().ageYears}</div>
        </div>
      </Show>
    </header>
  );
}

function ProfessionSelector() {
  const items = listProfessions();
  return (
    <section>
      <h2 style={{ margin: '0 0 0.5rem' }}>Pick a profession</h2>
      <p style={{ color: 'var(--text-muted)', margin: '0 0 1rem' }}>
        Age 24, $500 starting cash. Salary randomized within range; student loan auto-created if applicable.
      </p>
      <div class="profession-grid">
        <For each={items}>
          {({ id, data }) => (
            <button
              class={`profession-card ${data.usesPsp ? 'psp' : ''}`}
              onClick={() => dispatch({ type: 'StartGame', profession: id })}
            >
              <div class="title">{data.title}</div>
              <div class="salary">
                ${data.salaryRange[0].toLocaleString()}–${data.salaryRange[1].toLocaleString()} · {Math.round(data.raise * 100)}% raise/yr
              </div>
              {data.studentLoan.principal > 0 && (
                <div class="loan">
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
    <section class="status-grid">
      <Stat label="Cash" value={`$${s().portfolio.cash.toFixed(0)}`}
        sub={s().negativeCashStreak > 0 ? `streak ${s().negativeCashStreak}/6` : `bank $${s().portfolio.bank.toFixed(0)}`}
        warn={s().portfolio.cash < 0} />
      <Stat label="Salary" value={`$${s().grossAnnual.toLocaleString()}`} sub={`fixed: $${s().fixedCosts}/mo`} />
      <Stat label="Happiness" value={`${s().happiness}`} sub="of 1000" />
      <Stat label="Loans" value={`$${totalLoans().toFixed(0)}`} sub={`${s().loans.length} active`} />
      <Stat label="Net Worth" value={`$${netWorth().toFixed(0)}`} sub="cash + assets − loans" />
    </section>
  );
}

function Stat(props: { label: string; value: string; sub?: string; warn?: boolean }) {
  return (
    <div class={`stat-card ${props.warn ? 'cash-warn' : ''}`}>
      <div class="label">{props.label}</div>
      <div class="value">{props.value}</div>
      {props.sub && <div class="sub">{props.sub}</div>}
    </div>
  );
}

function ActionBar() {
  const disabled = () => !!gameState().gameOver;
  return (
    <div class="action-bar">
      <button class="primary" onClick={() => dispatch({ type: 'AdvanceMonth' })} disabled={disabled()}>
        End Turn →
      </button>
      <div class="spacer" />
      <button onClick={() => { void resetGame(); }}>Reset</button>
    </div>
  );
}

function Bank() {
  const [amount, setAmount] = createSignal(500);
  const disabled = () => !!gameState().gameOver;
  return (
    <section class="panel">
      <h3>Bank</h3>
      <div class="row">
        <span>Cash <span class="meta">${gameState().portfolio.cash.toFixed(0)}</span></span>
        <span>Bank <span class="meta">${gameState().portfolio.bank.toFixed(0)}</span></span>
      </div>
      <div style={{ display: 'flex', gap: '0.5rem', 'margin-top': '0.5rem' }}>
        <input type="number" min="1" value={amount()} onInput={e => setAmount(Number(e.currentTarget.value))} style={{ width: '6rem' }} />
        <button onClick={() => dispatch({ type: 'Deposit', amount: amount() })} disabled={disabled()}>Deposit</button>
        <button onClick={() => dispatch({ type: 'Withdraw', amount: amount() })} disabled={disabled()}>Withdraw</button>
      </div>
    </section>
  );
}

function Loans() {
  return (
    <section class="panel">
      <h3>Loans</h3>
      <Show when={gameState().loans.length > 0} fallback={<div class="empty">No active loans.</div>}>
        <For each={gameState().loans}>
          {loan => (
            <div class="row">
              <span>
                <strong>{loan.kind}</strong>
                <div class="meta">${loan.balance.toFixed(0)} balance · ${loan.monthlyPayment.toFixed(0)}/mo @ {(loan.annualRate * 100).toFixed(1)}%</div>
              </span>
              <button onClick={() => dispatch({ type: 'PayLoanExtra', loanId: loan.id, amount: 1000 })}>+$1k</button>
            </div>
          )}
        </For>
      </Show>
    </section>
  );
}

function Investments() {
  const s = () => gameState();
  const [showStockModal, setShowStockModal] = createSignal(false);
  const [cryptoSymbol, setCryptoSymbol] = createSignal('BTC');
  const [cryptoUnits, setCryptoUnits] = createSignal(0.01);
  const disabled = () => !!s().gameOver;

  return (
    <section class="panel">
      <h3>Investments · stocks ${stockValue().toFixed(0)} · crypto ${cryptoValue().toFixed(0)}</h3>
      <button onClick={() => setShowStockModal(true)} disabled={disabled()} style={{ 'margin-bottom': '0.5rem' }}>
        Browse stocks…
      </button>
      <For each={Object.entries(s().portfolio.stocks)}>
        {([sym, shares]) => {
          const price = stockPrice(sym, s().currentYear, s().currentMonth);
          return (
            <div class="row">
              <span><strong>{sym}</strong> <span class="meta">{shares} sh @ ${price.toFixed(2)} = ${(shares * price).toFixed(0)}</span></span>
              <button onClick={() => dispatch({ type: 'SellStock', symbol: sym, shares })}>Sell all</button>
            </div>
          );
        }}
      </For>

      <div style={{ 'margin-top': '0.5rem' }}>
        <Show when={listCryptos(s().currentYear).length > 0} fallback={<div class="empty">Crypto unavailable (BTC launches 2009).</div>}>
          <div style={{ display: 'flex', gap: '0.35rem', 'flex-wrap': 'wrap', 'align-items': 'center' }}>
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
          {([sym, units]) => {
            const price = cryptoPrice(sym, s().currentYear, s().currentMonth);
            return (
              <div class="row">
                <span><strong>{sym}</strong> <span class="meta">{units.toFixed(4)} @ ${price.toFixed(2)} = ${(units * price).toFixed(0)}</span></span>
              </div>
            );
          }}
        </For>
      </div>

      <Show when={showStockModal()}>
        <StockBrowserModal onClose={() => setShowStockModal(false)} />
      </Show>
    </section>
  );
}

function StockBrowserModal(props: { onClose: () => void }) {
  const s = () => gameState();
  const [shares, setShares] = createSignal<Record<string, number>>({});
  const grouped = (): Map<string, Array<{ symbol: string; data: StockData }>> => {
    const m = new Map<string, Array<{ symbol: string; data: StockData }>>();
    for (const { symbol, data } of listStocks()) {
      const list = m.get(data.sector) ?? [];
      list.push({ symbol, data });
      m.set(data.sector, list);
    }
    return m;
  };
  const disabled = () => !!s().gameOver;

  return (
    <Modal title="Buy stocks" onClose={props.onClose}>
      <div style={{ 'font-size': '0.85rem', color: 'var(--text-muted)', 'margin-bottom': '0.5rem' }}>
        Current month: {s().currentYear}-{String(s().currentMonth).padStart(2, '0')}. Prices deterministic.
      </div>
      <For each={[...grouped().entries()]}>
        {([sector, list]) => (
          <>
            <div class="stock-row sector-header">{sector}</div>
            <For each={list}>
              {({ symbol, data }) => {
                const price = stockPrice(symbol, s().currentYear, s().currentMonth);
                return (
                  <div class="stock-row">
                    <div class="symbol">{symbol}</div>
                    <div class="name">{data.name}</div>
                    <div class="price">${price.toFixed(2)}</div>
                    <input type="number" min="1" value={shares()[symbol] ?? 1}
                      onInput={e => setShares(prev => ({ ...prev, [symbol]: Number(e.currentTarget.value) }))} />
                    <button
                      onClick={() => dispatch({ type: 'BuyStock', symbol, shares: shares()[symbol] ?? 1 })}
                      disabled={disabled()}>Buy</button>
                  </div>
                );
              }}
            </For>
          </>
        )}
      </For>
    </Modal>
  );
}

function Assets() {
  const s = () => gameState();
  const disabled = () => !!s().gameOver;
  return (
    <section class="panel">
      <h3>Assets · cars ${carValue().toFixed(0)} · real estate ${propertyValue().toFixed(0)}</h3>

      <div style={{ display: 'flex', gap: '0.25rem', 'flex-wrap': 'wrap', 'margin-bottom': '0.5rem' }}>
        <For each={Object.entries(cars)}>
          {([id, data]) => {
            const available = (data.startYear ?? 0) <= s().currentYear;
            return (
              <button
                onClick={() => dispatch({ type: 'BuyCar', catalogId: id, financed: false })}
                disabled={disabled() || !available}
                style={{ 'font-size': '0.75rem', padding: '0.25rem 0.5rem' }}
                title={available ? 'Buy with cash' : `Available from ${data.startYear}`}
              >
                {data.name} — ${data.price.toLocaleString()}
              </button>
            );
          }}
        </For>
      </div>
      <For each={s().cars}>
        {car => {
          const months = monthsBetween(car.purchasedAt.year, car.purchasedAt.month, s().currentYear, s().currentMonth);
          const value = carCurrentValue(car.purchasePrice, months);
          return (
            <div class="row">
              <span>{cars[car.catalogId]?.name ?? car.catalogId} <span class="meta">owned {months}mo · ${value.toFixed(0)}</span></span>
              <button onClick={() => dispatch({ type: 'SellCar', carId: car.id })}>Sell</button>
            </div>
          );
        }}
      </For>

      <div style={{ display: 'flex', gap: '0.25rem', 'flex-wrap': 'wrap', 'margin-top': '0.5rem' }}>
        <For each={Object.entries(realEstate) as Array<[PropertyType, typeof realEstate[PropertyType]]>}>
          {([type, data]) => (
            <button
              onClick={() => dispatch({ type: 'BuyProperty', propertyType: type, financed: true })}
              disabled={disabled()}
              style={{ 'font-size': '0.75rem', padding: '0.25rem 0.5rem' }}
              title="Mortgage with 20% down"
            >
              {data.name} — ${data.basePrice.toLocaleString()} (20% down)
            </button>
          )}
        </For>
      </div>
      <For each={s().properties}>
        {property => {
          const months = monthsBetween(property.purchasedAt.year, property.purchasedAt.month, s().currentYear, s().currentMonth);
          const value = propertyCurrentValue(property.purchasePrice, months);
          return (
            <div class="row">
              <span>{realEstate[property.type].name} <span class="meta">owned {months}mo · ${value.toFixed(0)}</span></span>
              <button onClick={() => dispatch({ type: 'SellProperty', propertyId: property.id })}>Sell</button>
            </div>
          );
        }}
      </For>
    </section>
  );
}

function PspPanel() {
  const psp = () => gameState().pspSystem!;
  const disabled = () => !!gameState().gameOver;
  return (
    <section class="panel" style={{ 'margin-top': '1rem', background: 'linear-gradient(135deg, #f5f7ff 0%, #faf5ff 100%)', 'border-color': '#c0a8ff' }}>
      <h3>🎓 Personal Software Process</h3>
      <div class="status-grid" style={{ 'margin-bottom': '0.5rem' }}>
        <Stat label="Productivity" value={`${psp().productivityScore.toFixed(0)}/100`} sub={psp().productivityScore >= 70 ? '✓ consult-ready' : `need ${70 - psp().productivityScore} more`} />
        <Stat label="Quality" value={`${psp().qualityScore.toFixed(0)}/100`} sub={`${psp().defectRate.toFixed(1)} def/1k LOC`} />
        <Stat label="Projects" value={`${psp().completedProjects}/${psp().totalProjects}`} sub={`${psp().totalTasks} tasks tracked`} />
        <Stat label="Hours" value={`${psp().totalHoursTracked.toFixed(0)}`} sub={`consulting earned $${psp().consultingIncome}`} />
      </div>
      <div style={{ display: 'flex', gap: '0.4rem', 'flex-wrap': 'wrap' }}>
        <button onClick={() => {
          const name = prompt('Project name?') ?? '';
          if (name) dispatch({ type: 'PspProjectCreate', name });
        }} disabled={disabled()}>+ Project</button>
        <button onClick={() => {
          const title = prompt('Task title?') ?? '';
          const hours = Number(prompt('Estimated hours?') ?? '4');
          if (title && hours > 0) dispatch({ type: 'PspTaskAdd', title, estimateHours: hours });
        }} disabled={disabled()}>+ Task</button>
        <button onClick={() => {
          const hours = Number(prompt('Hours worked?') ?? '4');
          if (hours > 0) dispatch({ type: 'PspRecordTime', hours });
        }} disabled={disabled()}>Record time</button>
        <button onClick={() => {
          const defects = Number(prompt('Defects found?') ?? '0');
          const loc = Number(prompt('Lines of code reviewed?') ?? '1000');
          if (defects >= 0 && loc > 0) dispatch({ type: 'PspRecordDefects', defects, loc });
        }} disabled={disabled()}>Record defects</button>
        <button
          onClick={() => dispatch({ type: 'PspConsult' })}
          disabled={disabled() || psp().monthsSinceLastConsult < 6 || psp().productivityScore < 70 || psp().qualityScore < 65}
          title={
            psp().monthsSinceLastConsult < 6 ? `Cooldown ${6 - psp().monthsSinceLastConsult}mo` :
            psp().productivityScore < 70 ? 'Need productivity ≥70' :
            psp().qualityScore < 65 ? 'Need quality ≥65' :
            'Earn $500-2000 consulting income'
          }
        >💼 Consult</button>
      </div>
    </section>
  );
}

function Modal(props: { title: string; onClose: () => void; children: JSX.Element }) {
  return (
    <div class="modal-backdrop" onClick={e => { if (e.target === e.currentTarget) props.onClose(); }}>
      <div class="modal">
        <div class="modal-header">
          <h2>{props.title}</h2>
          <button class="close" onClick={props.onClose}>×</button>
        </div>
        <div class="modal-body">{props.children}</div>
      </div>
    </div>
  );
}

function RecentLog() {
  return (
    <section>
      <h3 style={{ margin: '0 0 0.5rem', 'font-size': '0.85rem', color: 'var(--text-muted)', 'text-transform': 'uppercase', 'letter-spacing': '0.05em' }}>
        Recent activity
      </h3>
      <ul class="log">
        <For each={gameState().recentLog} fallback={<li class="info" style={{ color: 'var(--text-muted)' }}>No activity yet.</li>}>
          {entry => <li class={entry.kind}>{entry.text}</li>}
        </For>
      </ul>
    </section>
  );
}

// Re-export type for tests that import this file
export type { LogEntry };
