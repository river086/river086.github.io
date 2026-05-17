import { For, Show, createSignal } from 'solid-js';
import { gameState, dispatch, carValue, propertyValue } from '../../store/game-store';
import { cars, realEstate } from '../../domain/data';
import { carCurrentValue, propertyCurrentValue, monthsBetween } from '../../domain/pricing';
import { money } from '../../lib/format';
import type { PropertyType } from '../../domain/types';

export function AssetsTab() {
  const s = () => gameState();
  const [financeCar, setFinanceCar] = createSignal(false);
  const disabled = () => !!s().gameOver;

  return (
    <div>
      <section class="card">
        <h3>Cars · {money(carValue())}</h3>
        <Show when={s().cars.length === 0} fallback={
          <For each={s().cars}>
            {car => {
              const months = monthsBetween(car.purchasedAt.year, car.purchasedAt.month, s().currentYear, s().currentMonth);
              const value = carCurrentValue(car.purchasePrice, months);
              return (
                <div class="row">
                  <span>
                    <strong>{cars[car.catalogId]?.name ?? car.catalogId}</strong>
                    <div class="meta">owned {months}mo · current value {money(value)}</div>
                  </span>
                  <button onClick={() => dispatch({ type: 'SellCar', carId: car.id })}>Sell</button>
                </div>
              );
            }}
          </For>
        }>
          <div class="meta">You don't own a car yet.</div>
        </Show>
        <div style={{ 'margin-top': '0.5rem' }}>
          <label style={{ display: 'flex', 'align-items': 'center', gap: '0.4rem', 'font-size': '0.85rem', 'margin-bottom': '0.4rem' }}>
            <input type="checkbox" checked={financeCar()} onInput={e => setFinanceCar(e.currentTarget.checked)} />
            Finance (20% down, 6% / 60 months)
          </label>
          <div style={{ display: 'grid', 'grid-template-columns': 'repeat(auto-fill, minmax(180px, 1fr))', gap: '0.4rem' }}>
            <For each={Object.entries(cars)}>
              {([id, data]) => {
                const available = (data.startYear ?? 0) <= s().currentYear;
                return (
                  <button
                    onClick={() => dispatch({ type: 'BuyCar', catalogId: id, financed: financeCar() })}
                    disabled={disabled() || !available}
                    title={available ? '' : `Available from ${data.startYear}`}
                    style={{ 'text-align': 'left', 'font-size': '0.82rem', padding: '0.55rem 0.7rem' }}
                  >
                    <div style={{ 'font-weight': 600 }}>{data.name}</div>
                    <div class="meta">{money(data.price)} · maint {money(data.maintenance)}/mo</div>
                  </button>
                );
              }}
            </For>
          </div>
        </div>
      </section>

      <section class="card">
        <h3>Real estate · {money(propertyValue())}</h3>
        <Show when={s().properties.length > 0}>
          <For each={s().properties}>
            {property => {
              const months = monthsBetween(property.purchasedAt.year, property.purchasedAt.month, s().currentYear, s().currentMonth);
              const value = propertyCurrentValue(property.purchasePrice, months);
              return (
                <div class="row">
                  <span>
                    <strong>{realEstate[property.type].name}</strong>
                    <div class="meta">owned {months}mo · current value {money(value)} · rent {money(realEstate[property.type].monthlyRent)}/mo</div>
                  </span>
                  <button onClick={() => dispatch({ type: 'SellProperty', propertyId: property.id })}>Sell</button>
                </div>
              );
            }}
          </For>
        </Show>
        <div style={{ display: 'grid', 'grid-template-columns': 'repeat(auto-fill, minmax(220px, 1fr))', gap: '0.4rem', 'margin-top': '0.5rem' }}>
          <For each={Object.entries(realEstate) as Array<[PropertyType, typeof realEstate[PropertyType]]>}>
            {([type, data]) => (
              <button
                onClick={() => dispatch({ type: 'BuyProperty', propertyType: type, financed: true })}
                disabled={disabled()}
                title="20% down + 30-year mortgage @ 6%"
                style={{ 'text-align': 'left', 'font-size': '0.82rem', padding: '0.55rem 0.7rem' }}
              >
                <div style={{ 'font-weight': 600 }}>{data.name}</div>
                <div class="meta">{money(data.basePrice)} · rent {money(data.monthlyRent)}/mo · maint {money(data.monthlyMaintenance)}/mo</div>
              </button>
            )}
          </For>
        </div>
      </section>
    </div>
  );
}
