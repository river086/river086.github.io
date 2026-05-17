import { Show, For } from 'solid-js';
import { pendingYearReview, dismissYearReview } from '../store/ui-store';
import { gameState } from '../store/game-store';
import { milestoneById } from '../domain/milestones';
import { money } from '../lib/format';

export function YearReviewModal() {
  return (
    <Show when={pendingYearReview()}>
      {ev => {
        const snap = () => ev().snapshot;
        const newIds = () => ev().newAchievements;
        // Compare against prior snapshot for trend
        const prior = () => {
          const history = gameState().yearHistory;
          // The just-ended year is already in history; find the one before
          const i = history.findIndex(s => s.year === snap().year);
          if (i > 0) return history[i - 1];
          return null;
        };
        const change = () => {
          const p = prior();
          if (!p) return null;
          return snap().netWorth - p.netWorth;
        };
        return (
          <div class="modal-backdrop" onClick={e => { if (e.target === e.currentTarget) dismissYearReview(); }}>
            <div class="modal-card">
              <div class="year-review">
                <div class="top">
                  <div class="age-banner">🎂 You're now {gameState().ageYears}</div>
                  <h2>{snap().year} in review</h2>
                </div>
                <div class="breakdown">
                  <div class="big-num"><span class="lbl">Net worth</span><span class="val">{money(snap().netWorth)}</span></div>
                  <Show when={change() !== null}>
                    <div class="big-num"><span class="lbl">Change vs last year</span><span class="val" style={{ color: (change() ?? 0) >= 0 ? 'var(--income)' : 'var(--expense)' }}>{money(change() ?? 0, { sign: true })}</span></div>
                  </Show>
                  <div class="big-num"><span class="lbl">Cash on hand</span><span class="val">{money(snap().cash)}</span></div>
                  <div class="big-num"><span class="lbl">Annual salary</span><span class="val">{money(snap().grossAnnual)}</span></div>
                  <div class="big-num"><span class="lbl">Happiness</span><span class="val">{snap().happiness}/1000</span></div>
                </div>
                <Show when={newIds().length > 0}>
                  <div style={{ 'font-weight': 600, 'margin-top': '0.5rem' }}>🏆 New achievements</div>
                  <ul class="ach-list">
                    <For each={newIds()}>
                      {id => {
                        const m = milestoneById(id);
                        if (!m) return null;
                        return <li><span>{m.emoji}</span><span>{m.label}</span></li>;
                      }}
                    </For>
                  </ul>
                </Show>
                <button class="primary huge" onClick={() => dismissYearReview()}>
                  Continue to {snap().year + 1}
                </button>
              </div>
            </div>
          </div>
        );
      }}
    </Show>
  );
}
