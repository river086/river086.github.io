import { For, Show, createMemo } from 'solid-js';
import { gameState, netWorth, dispatch } from '../../store/game-store';
import {
  realtimeMode, setRealtimeMode, monthProgress,
} from '../../store/ui-store';
import { startTimer, stopTimer } from '../../store/game-store';
import { computeNetMonthlySalary, loanPaymentBreakdown } from '../../domain/finance';
import { money, moneyShort, monthLabel } from '../../lib/format';

export function HomeTab() {
  const s = () => gameState();

  const previewSalary = createMemo(() => computeNetMonthlySalary(s().grossAnnual));
  const previewLoanCost = createMemo(() => s().loans.reduce((sum, l) => {
    const { interest, principal } = loanPaymentBreakdown(l);
    return sum + interest + principal;
  }, 0));
  const previewTotalOut = createMemo(() => s().fixedCosts + previewLoanCost());
  const previewNet = createMemo(() => previewSalary() - previewTotalOut());

  const nwTrend = createMemo(() => {
    const history = s().yearHistory;
    if (history.length === 0) return null;
    const last = history[history.length - 1];
    if (!last) return null;
    return netWorth() - last.netWorth;
  });

  const toggleRealtime = (): void => {
    const next = !realtimeMode();
    setRealtimeMode(next);
    if (next) startTimer(); else stopTimer();
  };

  return (
    <div>
      <section class="hero" aria-label="Current standing">
        <div class="label-row">CASH</div>
        <div class={`cash ${s().portfolio.cash < 0 ? 'negative' : ''}`} aria-live="polite">
          {money(s().portfolio.cash)}
        </div>
        <div class="net-worth">
          Net worth <strong>{money(netWorth())}</strong>
          <Show when={nwTrend() !== null}>
            <span class={`trend ${(nwTrend() ?? 0) >= 0 ? 'up' : 'down'}`}>
              {' '}{(nwTrend() ?? 0) >= 0 ? '↗' : '↘'} {moneyShort(Math.abs(nwTrend() ?? 0))} this year
            </span>
          </Show>
        </div>
        <div class="happiness-bar" aria-label={`Happiness ${s().happiness} of 1000`}>
          <span aria-hidden="true">😊</span>
          <div class="track"><div class="fill" style={{ width: `${Math.min(100, s().happiness / 10)}%` }} /></div>
          <span style={{ 'font-variant-numeric': 'tabular-nums' }}>{s().happiness}</span>
        </div>
      </section>

      <section class="end-turn-section">
        <button class="primary huge" onClick={() => dispatch({ type: 'AdvanceMonth' })} disabled={!!s().gameOver}>
          End {monthLabel(s().currentYear, s().currentMonth)} →
        </button>
        <div class="preview">
          Expect <span class="pos">{money(previewSalary(), { sign: true })}</span> salary,
          {' '}<span class="neg">{money(-previewTotalOut(), { sign: true })}</span> costs ·
          {' '}net <span class={previewNet() >= 0 ? 'pos' : 'neg'}>{money(previewNet(), { sign: true })}</span>
        </div>
        <div class="realtime-row">
          <span class="label">Real-time mode (60s = 1 month)</span>
          <button
            class={`toggle ${realtimeMode() ? 'on' : ''}`}
            onClick={toggleRealtime}
            aria-label="Toggle real-time mode"
            aria-pressed={realtimeMode()}
          />
        </div>
        <Show when={realtimeMode()}>
          <div class="month-progress"><div class="fill" style={{ width: `${monthProgress() * 100}%` }} /></div>
        </Show>
      </section>

      <section class="card">
        <h3>Recent activity</h3>
        <ul class="log">
          <For each={s().recentLog.slice(0, 6)} fallback={<li class="info" style={{ color: 'var(--text-muted)' }}>Nothing yet — End Turn to start the first month.</li>}>
            {entry => <li class={entry.kind}>{entry.text}</li>}
          </For>
        </ul>
      </section>
    </div>
  );
}
