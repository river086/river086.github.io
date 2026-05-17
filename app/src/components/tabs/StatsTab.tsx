import { For, Show, createMemo } from 'solid-js';
import { gameState, netWorth, dispatch } from '../../store/game-store';
import { Sparkline } from '../Sparkline';
import { milestoneById } from '../../domain/milestones';
import { money } from '../../lib/format';

export function StatsTab() {
  const s = () => gameState();
  const series = createMemo(() => {
    const history = s().yearHistory.map(snap => snap.netWorth);
    return [...history, netWorth()];
  });
  const happinessSeries = createMemo(() => {
    const history = s().yearHistory.map(snap => snap.happiness);
    return [...history, s().happiness];
  });

  return (
    <div>
      <section class="card">
        <h3>Net worth over time</h3>
        <div style={{ 'margin-bottom': '0.5rem', 'font-size': '1.4rem', 'font-weight': 700 }}>
          {money(netWorth())}
        </div>
        <Sparkline data={series()} height={90} />
        <div class="meta" style={{ 'margin-top': '0.4rem' }}>
          {s().yearHistory.length === 0
            ? 'Complete your first year to see the curve.'
            : `Tracking ${s().yearHistory.length + 1} data points (annual + current).`}
        </div>
      </section>

      <section class="card">
        <h3>Happiness over time</h3>
        <Sparkline data={happinessSeries()} height={60} />
        <div class="meta" style={{ 'margin-top': '0.4rem' }}>Currently {s().happiness}/1000</div>
      </section>

      <section class="card">
        <h3>Achievements ({s().achievements.length})</h3>
        <Show when={s().achievements.length > 0} fallback={<div class="meta">No achievements yet. Most unlock at year-end.</div>}>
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
        </Show>
      </section>

      <Show when={s().pspSystem}>
        {psp => (
          <section class="card psp-card">
            <h3>🎓 Personal Software Process</h3>
            <div class="big-num"><span class="lbl">Productivity</span><span class="val">{psp().productivityScore.toFixed(0)} / 100</span></div>
            <div class="big-num"><span class="lbl">Quality</span><span class="val">{psp().qualityScore.toFixed(0)} / 100</span></div>
            <div class="big-num"><span class="lbl">Defect rate</span><span class="val">{psp().defectRate.toFixed(1)} / 1k LOC</span></div>
            <div class="big-num"><span class="lbl">Projects</span><span class="val">{psp().completedProjects} / {psp().totalProjects}</span></div>
            <div class="big-num"><span class="lbl">Hours logged</span><span class="val">{psp().totalHoursTracked.toFixed(0)}</span></div>
            <div class="big-num"><span class="lbl">Consulting earned</span><span class="val">{money(psp().consultingIncome)}</span></div>

            <div style={{ display: 'flex', gap: '0.4rem', 'flex-wrap': 'wrap', 'margin-top': '0.75rem' }}>
              <button onClick={() => {
                const name = prompt('Project name?') ?? '';
                if (name) dispatch({ type: 'PspProjectCreate', name });
              }} disabled={!!s().gameOver}>+ Project</button>
              <button onClick={() => {
                const title = prompt('Task title?') ?? '';
                const hours = Number(prompt('Estimated hours?') ?? '4');
                if (title && hours > 0) dispatch({ type: 'PspTaskAdd', title, estimateHours: hours });
              }} disabled={!!s().gameOver}>+ Task</button>
              <button onClick={() => {
                const hours = Number(prompt('Hours worked?') ?? '4');
                if (hours > 0) dispatch({ type: 'PspRecordTime', hours });
              }} disabled={!!s().gameOver}>Record time</button>
              <button onClick={() => {
                const defects = Number(prompt('Defects found?') ?? '0');
                const loc = Number(prompt('Lines of code reviewed?') ?? '1000');
                if (defects >= 0 && loc > 0) dispatch({ type: 'PspRecordDefects', defects, loc });
              }} disabled={!!s().gameOver}>Record defects</button>
              <button
                class="primary"
                onClick={() => dispatch({ type: 'PspConsult' })}
                disabled={
                  !!s().gameOver
                  || psp().monthsSinceLastConsult < 6
                  || psp().productivityScore < 70
                  || psp().qualityScore < 65
                }
                title={
                  psp().monthsSinceLastConsult < 6 ? `Cooldown ${6 - psp().monthsSinceLastConsult}mo` :
                  psp().productivityScore < 70 ? 'Need productivity ≥70' :
                  psp().qualityScore < 65 ? 'Need quality ≥65' :
                  'Earn $500–2000 consulting'
                }
              >💼 Consult</button>
            </div>
          </section>
        )}
      </Show>
    </div>
  );
}
