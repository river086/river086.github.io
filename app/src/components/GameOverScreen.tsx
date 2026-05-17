import { For, Show, createMemo } from 'solid-js';
import { gameState, netWorth, resetGame } from '../store/game-store';
import { Sparkline } from './Sparkline';
import { milestoneById } from '../domain/milestones';
import { money } from '../lib/format';
import { listProfessions } from '../domain/data';

export function GameOverScreen() {
  const s = () => gameState();
  const series = createMemo(() => {
    const history = s().yearHistory.map(snap => snap.netWorth);
    return [...history, netWorth()];
  });
  const monthsPlayed = createMemo(() => {
    return (s().currentYear - 2000) * 12 + (s().currentMonth - 1);
  });
  const profession = createMemo(() => listProfessions().find(p => p.id === s().professionId));

  return (
    <div class="screen">
      <div class="gameover-screen">
        <h1>🏁 Final Score</h1>
        <Show when={s().gameOver}>
          {go => <div class="reason">{go().reason}</div>}
        </Show>
        <div class="final-stats">
          <div class="stat"><div class="lbl">Net worth</div><div class="val">{money(netWorth())}</div></div>
          <div class="stat"><div class="lbl">Happiness</div><div class="val">{s().happiness} / 1000</div></div>
          <div class="stat"><div class="lbl">Months played</div><div class="val">{monthsPlayed()} / 300</div></div>
          <div class="stat"><div class="lbl">Achievements</div><div class="val">{s().achievements.length}</div></div>
        </div>
        <Show when={profession()}>
          {p => <div style={{ color: 'var(--text-muted)', 'margin-bottom': '1rem' }}>Played as <strong>{p().data.title}</strong></div>}
        </Show>
        <Show when={series().length >= 2}>
          <div class="card" style={{ 'text-align': 'left' }}>
            <h3>Your journey</h3>
            <Sparkline data={series()} height={120} />
          </div>
        </Show>
        <Show when={s().achievements.length > 0}>
          <div class="card" style={{ 'text-align': 'left' }}>
            <h3>Achievements earned</h3>
            <div class="ach-grid">
              <For each={s().achievements}>
                {id => {
                  const m = milestoneById(id);
                  if (!m) return null;
                  return (
                    <div class="ach-tile">
                      <div class="emoji">{m.emoji}</div>
                      <div class="label">{m.label}</div>
                    </div>
                  );
                }}
              </For>
            </div>
          </div>
        </Show>
        <button class="primary huge" style={{ 'margin-top': '1rem' }} onClick={() => void resetGame()}>
          Play Again
        </button>
      </div>
    </div>
  );
}
