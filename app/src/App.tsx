import { Show, For } from 'solid-js';
import { gameState, netWorth, totalEvents, dispatch, resetGame } from './store/game-store';
import { listProfessions } from './domain/data';

export default function App() {
  return (
    <main style={{ 'font-family': 'system-ui, sans-serif', padding: '1rem', 'max-width': '900px', margin: '0 auto' }}>
      <h1>SimLifeGame v2 — scaffold</h1>
      <Show when={gameState().professionId} fallback={<ProfessionSelector />}>
        <StatusBar />
        <ActionBar />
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
      <div style={{
        display: 'grid',
        'grid-template-columns': 'repeat(auto-fill, minmax(240px, 1fr))',
        gap: '0.75rem',
      }}>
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
      'grid-template-columns': 'repeat(auto-fit, minmax(180px, 1fr))',
      gap: '0.75rem',
      'margin-bottom': '1rem',
    }}>
      <StatCard label="Date" value={`${s().currentYear}-${String(s().currentMonth).padStart(2, '0')}`} sub={`age ${s().ageYears}`} />
      <StatCard label="Cash" value={`$${s().portfolio.cash.toFixed(0)}`} />
      <StatCard label="Gross Annual" value={`$${s().grossAnnual.toLocaleString()}`} sub={`fixed: $${s().fixedCosts}/mo`} />
      <StatCard label="Net Worth" value={`$${netWorth().toFixed(0)}`} sub={`loans: ${s().loans.length}`} />
    </section>
  );
}

function StatCard(props: { label: string; value: string; sub?: string }) {
  return (
    <div style={{ background: '#f5f5f7', padding: '0.75rem', 'border-radius': '6px' }}>
      <div style={{ 'font-size': '0.75rem', color: '#666', 'text-transform': 'uppercase' }}>{props.label}</div>
      <div style={{ 'font-size': '1.4rem', 'font-weight': 'bold' }}>{props.value}</div>
      {props.sub && <div style={{ 'font-size': '0.75rem', color: '#888' }}>{props.sub}</div>}
    </div>
  );
}

function ActionBar() {
  return (
    <div style={{ display: 'flex', gap: '0.5rem', 'flex-wrap': 'wrap' }}>
      <button onClick={() => dispatch({ type: 'AdvanceMonth' })}>End Turn</button>
      <button onClick={() => dispatch({ type: 'BuyStock', symbol: 'AAPL', shares: 1 })}>
        Buy 1 AAPL ($100)
      </button>
      <button onClick={() => dispatch({ type: 'SellStock', symbol: 'AAPL', shares: 1 })}>
        Sell 1 AAPL
      </button>
      <button onClick={() => { void resetGame(); }} style={{ 'margin-left': 'auto' }}>
        Reset
      </button>
    </div>
  );
}
