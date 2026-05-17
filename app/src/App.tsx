import { Show } from 'solid-js';
import { gameState, netWorth, dispatch } from './store/game-store';

export default function App() {
  return (
    <main style={{ 'font-family': 'system-ui, sans-serif', padding: '1rem', 'max-width': '640px' }}>
      <h1>SimLifeGame v2 — scaffold</h1>
      <Show
        when={gameState().professionId}
        fallback={
          <button onClick={() => dispatch({ type: 'StartGame', profession: 'software_developer' })}>
            Start as Software Developer
          </button>
        }
      >
        <StatusBar />
        <div style={{ 'margin-top': '1rem', display: 'flex', gap: '0.5rem', 'flex-wrap': 'wrap' }}>
          <button onClick={() => dispatch({ type: 'AdvanceMonth' })}>End Turn</button>
          <button onClick={() => dispatch({ type: 'BuyStock', symbol: 'AAPL', shares: 1 })}>
            Buy 1 AAPL ($100)
          </button>
          <button onClick={() => dispatch({ type: 'SellStock', symbol: 'AAPL', shares: 1 })}>
            Sell 1 AAPL
          </button>
        </div>
      </Show>
    </main>
  );
}

function StatusBar() {
  return (
    <section>
      <p>Year {gameState().currentYear}, Month {gameState().currentMonth} (age {gameState().ageYears})</p>
      <p>Cash: ${gameState().portfolio.cash.toFixed(2)}</p>
      <p>Stocks: {JSON.stringify(gameState().portfolio.stocks)}</p>
      <p>Net Worth: ${netWorth().toFixed(2)}</p>
    </section>
  );
}
