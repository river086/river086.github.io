import { For, Show, createSignal, createMemo } from 'solid-js';
import { gameState, dispatch } from '../../store/game-store';
import { computeNetMonthlySalary } from '../../domain/finance';
import { money } from '../../lib/format';

const LOAN_ICONS: Record<string, string> = { student: '🎓', car: '🚗', mortgage: '🏠' };

export function MoneyTab() {
  const s = () => gameState();
  const [amount, setAmount] = createSignal(500);
  const [extraAmount, setExtraAmount] = createSignal(1000);

  const netSalary = createMemo(() => computeNetMonthlySalary(s().grossAnnual));
  const freeBudget = createMemo(() => netSalary() - s().fixedCosts);
  const disabled = () => !!s().gameOver;

  return (
    <div>
      <section class="card">
        <h3>Cash & bank</h3>
        <div class="big-num"><span class="lbl">Cash</span><span class="val">{money(s().portfolio.cash)}</span></div>
        <div class="big-num"><span class="lbl">Bank</span><span class="val">{money(s().portfolio.bank)}</span></div>
        <div style={{ display: 'flex', gap: '0.5rem', 'margin-top': '0.5rem', 'flex-wrap': 'wrap' }}>
          <input type="number" min="1" value={amount()} onInput={e => setAmount(Number(e.currentTarget.value))} style={{ width: '7rem' }} />
          <button onClick={() => dispatch({ type: 'Deposit', amount: amount() })} disabled={disabled()}>Deposit</button>
          <button onClick={() => dispatch({ type: 'Withdraw', amount: amount() })} disabled={disabled()}>Withdraw</button>
        </div>
      </section>

      <section class="card">
        <h3>Income & costs</h3>
        <div class="big-num"><span class="lbl">Gross annual salary</span><span class="val">{money(s().grossAnnual)}</span></div>
        <div class="big-num"><span class="lbl">Net per month (after tax + health)</span><span class="val" style={{ color: 'var(--income)' }}>{money(netSalary(), { sign: true })}</span></div>
        <div class="big-num"><span class="lbl">Fixed costs per month</span><span class="val" style={{ color: 'var(--expense)' }}>{money(-s().fixedCosts, { sign: true })}</span></div>
        <div class="big-num" style={{ 'border-top': '1px solid var(--border)', 'padding-top': '0.6rem' }}>
          <span class="lbl">Free to invest / save</span>
          <span class="val" style={{ color: freeBudget() >= 0 ? 'var(--income)' : 'var(--expense)' }}>{money(freeBudget(), { sign: true })}</span>
        </div>
      </section>

      <section class="card">
        <h3>Loans</h3>
        <Show when={s().loans.length > 0} fallback={<div class="row"><span class="empty">No active loans 🎉</span></div>}>
          <For each={s().loans}>
            {loan => (
              <div class="row">
                <span>
                  <strong>{LOAN_ICONS[loan.kind] ?? '💳'} {loan.kind}</strong>
                  <div class="meta">{money(loan.balance)} @ {(loan.annualRate * 100).toFixed(1)}% · {money(loan.monthlyPayment)}/mo</div>
                </span>
                <button onClick={() => dispatch({ type: 'PayLoanExtra', loanId: loan.id, amount: extraAmount() })} disabled={disabled()}>
                  Pay {money(extraAmount())}
                </button>
              </div>
            )}
          </For>
          <div style={{ 'margin-top': '0.5rem', display: 'flex', gap: '0.5rem', 'align-items': 'center' }}>
            <span class="meta">Extra payment amount:</span>
            <input type="number" min="100" step="100" value={extraAmount()} onInput={e => setExtraAmount(Number(e.currentTarget.value))} style={{ width: '7rem' }} />
          </div>
        </Show>
      </section>

      <Show when={s().negativeCashStreak > 0}>
        <section class="card" style={{ background: 'var(--danger-bg)', 'border-color': 'var(--danger-border)' }}>
          <strong>⚠️ Cash is negative</strong> for {s().negativeCashStreak} month{s().negativeCashStreak > 1 ? 's' : ''} in a row.
          Game ends at 6. Withdraw from bank or sell an asset.
        </section>
      </Show>
    </div>
  );
}
