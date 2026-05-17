import { For } from 'solid-js';
import { tab, setTab, type Tab } from '../store/ui-store';

const ITEMS: Array<{ id: Tab; icon: string; label: string }> = [
  { id: 'home', icon: '🏠', label: 'Home' },
  { id: 'money', icon: '💰', label: 'Money' },
  { id: 'invest', icon: '📈', label: 'Invest' },
  { id: 'assets', icon: '🏘', label: 'Assets' },
  { id: 'stats', icon: '📊', label: 'Stats' },
];

export function BottomNav() {
  return (
    <nav class="bottom-nav" aria-label="Main">
      <For each={ITEMS}>
        {item => (
          <button
            class={tab() === item.id ? 'active' : ''}
            onClick={() => setTab(item.id)}
            aria-label={item.label}
            aria-current={tab() === item.id ? 'page' : undefined}
          >
            <span class="icon" aria-hidden="true">{item.icon}</span>
            <span>{item.label}</span>
          </button>
        )}
      </For>
    </nav>
  );
}
