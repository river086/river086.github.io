import { Show } from 'solid-js';
import { setScreen } from '../store/ui-store';
import { gameState, totalEvents, resetGame } from '../store/game-store';

export function Welcome() {
  const hasSave = () => gameState().professionId !== null;
  return (
    <section class="welcome">
      <div class="logo" aria-hidden="true">🌆</div>
      <h1>Vegas-Life</h1>
      <p class="tagline">
        Live 25 years in 30 minutes. Pick a career, manage your money, and see where life takes you.
      </p>
      <div class="actions">
        <Show
          when={hasSave()}
          fallback={
            <button class="primary huge" onClick={() => setScreen('profession')}>
              Start New Game
            </button>
          }
        >
          <button class="primary huge" onClick={() => setScreen('game')}>
            Continue ({totalEvents()} events saved)
          </button>
          <button onClick={() => void resetGame()}>Start over</button>
        </Show>
      </div>
    </section>
  );
}
