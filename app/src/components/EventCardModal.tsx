import { pendingEventCard, dismissEventCard } from '../store/ui-store';
import { events as eventsCatalog } from '../domain/data';
import { Show } from 'solid-js';
import { money } from '../lib/format';

const EVENT_ICONS: Record<string, string> = {
  travel_trip: '✈️',
  car_repair: '🔧',
  bonus: '🎉',
  medical_expense: '🩺',
  friend_wedding: '💒',
  no_event: '🌤',
};

export function EventCardModal() {
  return (
    <Show when={pendingEventCard()}>
      {card => {
        const detail = () => eventsCatalog.find(e => e.id === card().cardId);
        const icon = () => EVENT_ICONS[card().cardId] ?? '📰';
        const cashIsCost = () => card().cashImpact > 0;
        return (
          <div class="modal-backdrop" onClick={e => { if (e.target === e.currentTarget) dismissEventCard(); }}>
            <div class="modal-card">
              <div class="event-modal">
                <div class="icon">{icon()}</div>
                <h2>{card().description}</h2>
                <p class="description">{detail()?.detailedDescription ?? ''}</p>
                <div class="impacts">
                  <Show when={card().cashImpact !== 0}>
                    <div class={`impact ${cashIsCost() ? 'neg' : 'pos'}`}>
                      <div class="impact-label">Cash</div>
                      <div class="impact-value">{money(-card().cashImpact, { sign: true })}</div>
                    </div>
                  </Show>
                  <Show when={card().happinessImpact !== 0}>
                    <div class={`impact ${card().happinessImpact >= 0 ? 'pos' : 'neg'}`}>
                      <div class="impact-label">Happiness</div>
                      <div class="impact-value">{card().happinessImpact >= 0 ? '+' : ''}{card().happinessImpact}</div>
                    </div>
                  </Show>
                </div>
                <button class="primary huge" onClick={() => dismissEventCard()}>Continue</button>
              </div>
            </div>
          </div>
        );
      }}
    </Show>
  );
}
