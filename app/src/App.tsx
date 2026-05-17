import { Show, For } from 'solid-js';
import { gameState, netWorth, totalEvents, dispatch, resetGame } from './store/game-store';
import { listProfessions } from './domain/data';
import type { LogEntry } from './domain/types';

export default function App() {
  return (
    <main style={{ 'font-family': 'system-ui, sans-serif', padding: '1rem', 'max-width': '900px', margin: '0 auto' }}>
      <h1>SimLifeGame v2 — scaffold</h1>
      <Show when={gameState().professionId} fallback={<ProfessionSelector />}>
        <Show when={gameState().gameOver}>
          {go => (
            <div style={{ padding: '1rem', background: '#fee', border: '1px solid #c00', 'border-radius': '6px', 'margin-bottom': '1rem' }}>
              <strong>Game Over.</strong> {go().reason}
              <button onClick={() => { void resetGame(); }} style={{ 'margin-left': '1rem' }}>Start Over</button>
            </div>
          )}
        </Show>
        <StatusBar />
        <ActionBar />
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
        Starting age 24, $500 cash. Salary is randomized within the listed range; student loan auto-created if applicable.
      </p>
      <div style={{ display: 'grid', 'grid-template-columns': 'repeat(auto-fill, minmax(240px, 1fr))', gap: '0.75rem' }}>
        <For each={items}>
          {({ id, data }) => (
            <button
              onClick={() => dispatch({ type: 'StartGame', profession: id })}
              style={{
                'text-align': 'left',
                padding: '0.75rem',
                border: '1px solid #ccc',
                'border-radius': '6px',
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
      'grid-template-columns': 'repeat(auto-fit, minmax(160px, 1fr))',
      gap: '0.75rem',
      'margin-bottom': '1rem',
    }}>
      <StatCard label="Date" value={`${s().currentYear}-${String(s().currentMonth).padStart(2, '0')}`} sub={`age ${s().ageYears}`} />
      <StatCard label="Cash" value={`$${s().portfolio.cash.toFixed(0)}`} sub={s().negativeCashStreak > 0 ? `streak ${s().negativeCashStreak}/6` : undefined} cashWarn={s().portfolio.cash < 0} />
      <StatCard label="Gross Annual" value={`$${s().grossAnnual.toLocaleString()}`} sub={`fixed: $${s().fixedCosts}/mo`} />
      <StatCard label="Happiness" value={`${s().happiness}`} sub="0 – 1000" />
      <StatCard label="Net Worth" value={`$${netWorth().toFixed(0)}`} sub={`loans: ${s().loans.length}`} />
    </section>
  );
}

function StatCard(props: { label: string; value: string; sub?: string; cashWarn?: boolean }) {
  return (
    <div style={{
      background: props.cashWarn ? '#fee' : '#f5f5f7',
      padding: '0.75rem',
      'border-radius': '6px',
      border: props.cashWarn ? '1px solid #c33' : 'none',
    }}>
      <div style={{ 'font-size': '0.75rem', color: '#666', 'text-transform': 'uppercase' }}>{props.label}</div>
      <div style={{ 'font-size': '1.4rem', 'font-weight': 'bold' }}>{props.value}</div>
      {props.sub && <div style={{ 'font-size': '0.75rem', color: '#888' }}>{props.sub}</div>}
    </div>
  );
}

function ActionBar() {
  const disabled = () => !!gameState().gameOver;
  return (
    <div style={{ display: 'flex', gap: '0.5rem', 'flex-wrap': 'wrap' }}>
      <button onClick={() => dispatch({ type: 'AdvanceMonth' })} disabled={disabled()}>End Turn</button>
      <button onClick={() => dispatch({ type: 'BuyStock', symbol: 'AAPL', shares: 1 })} disabled={disabled()}>
        Buy 1 AAPL ($100)
      </button>
      <button onClick={() => dispatch({ type: 'SellStock', symbol: 'AAPL', shares: 1 })} disabled={disabled()}>
        Sell 1 AAPL
      </button>
      <button onClick={() => { void resetGame(); }} style={{ 'margin-left': 'auto' }}>
        Reset
      </button>
    </div>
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
  return {
    padding: '0.25rem 0',
    'border-bottom': '1px solid #eee',
    color,
  };
}
