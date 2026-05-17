import { For, createMemo, createSignal } from 'solid-js';
import { listProfessions } from '../domain/data';
import { dispatch } from '../store/game-store';
import { setScreen } from '../store/ui-store';
import type { ProfessionId, ProfessionData } from '../domain/types';

// Hand-picked "approachable" starters for first-time players.
const RECOMMENDED: ProfessionId[] = ['teacher_elementary', 'registered_nurse', 'electrician'];

export function ProfessionPicker() {
  const [query, setQuery] = createSignal('');
  const items = createMemo(() => {
    const q = query().trim().toLowerCase();
    const all = listProfessions();
    if (!q) return all;
    return all.filter(({ id, data }) =>
      id.includes(q) || data.title.toLowerCase().includes(q),
    );
  });
  const recommended = createMemo(() => listProfessions().filter(p => RECOMMENDED.includes(p.id)));
  const others = createMemo(() => items().filter(p => !RECOMMENDED.includes(p.id)));

  const start = (id: ProfessionId): void => {
    dispatch({ type: 'StartGame', profession: id });
  };

  return (
    <div>
      <div class="picker-header">
        <div>
          <h2 style={{ margin: 0, 'font-size': '1.5rem' }}>Pick your career</h2>
          <p style={{ color: 'var(--text-muted)', margin: '0.25rem 0 0', 'font-size': '0.9rem' }}>
            Age 24, $500 starting cash. Salary randomized within range.
          </p>
        </div>
        <button class="ghost" onClick={() => setScreen('welcome')}>← Back</button>
      </div>

      <div style={{ display: query() ? 'none' : 'block' }}>
        <div class="picker-section-title">⭐ Recommended for first-timers</div>
        <div class="profession-grid">
          <For each={recommended()}>
            {({ id, data }) => <Card id={id} data={data} onPick={() => start(id)} />}
          </For>
        </div>
      </div>

      <div class="picker-section-title">{query() ? `Matching "${query()}"` : 'All 31 careers'}</div>
      <div class="filter-bar">
        <input
          type="search"
          placeholder="Search by name…"
          value={query()}
          onInput={e => setQuery(e.currentTarget.value)}
        />
      </div>
      <div class="profession-grid">
        <For each={query() ? items() : others()} fallback={<div class="row"><span class="empty">No matches.</span></div>}>
          {({ id, data }) => <Card id={id} data={data} onPick={() => start(id)} />}
        </For>
      </div>
    </div>
  );
}

function Card(props: { id: ProfessionId; data: ProfessionData; onPick: () => void }) {
  return (
    <button class={`profession-card ${props.data.usesPsp ? 'psp' : ''}`} onClick={props.onPick}>
      <div class="ptitle">{props.data.title}</div>
      <div class="salary">
        ${props.data.salaryRange[0].toLocaleString()}–${props.data.salaryRange[1].toLocaleString()} · {Math.round(props.data.raise * 100)}% raise/yr
      </div>
      {props.data.studentLoan.principal > 0 ? (
        <div class="loan">
          ${props.data.studentLoan.principal.toLocaleString()} loan @ {Math.round(props.data.studentLoan.annualRate * 100)}%
        </div>
      ) : (
        <div class="no-loan">No student loan ✓</div>
      )}
    </button>
  );
}
