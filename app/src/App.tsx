import { Match, Show, Switch } from 'solid-js';
import { gameState } from './store/game-store';
import { screen, tab } from './store/ui-store';
import { Welcome } from './components/Welcome';
import { ProfessionPicker } from './components/ProfessionPicker';
import { BottomNav } from './components/BottomNav';
import { EventCardModal } from './components/EventCardModal';
import { YearReviewModal } from './components/YearReviewModal';
import { GameOverScreen } from './components/GameOverScreen';
import { HomeTab } from './components/tabs/HomeTab';
import { MoneyTab } from './components/tabs/MoneyTab';
import { InvestTab } from './components/tabs/InvestTab';
import { AssetsTab } from './components/tabs/AssetsTab';
import { StatsTab } from './components/tabs/StatsTab';
import { listProfessions } from './domain/data';
import { monthLabel } from './lib/format';

export default function App() {
  return (
    <div class="app-root">
      <Show
        when={!gameState().gameOver}
        fallback={<GameOverScreen />}
      >
        <Switch>
          <Match when={screen() === 'welcome'}>
            <div class="screen"><Welcome /></div>
          </Match>
          <Match when={screen() === 'profession'}>
            <div class="screen"><ProfessionPicker /></div>
          </Match>
          <Match when={screen() === 'game'}>
            <GameShell />
          </Match>
        </Switch>
      </Show>
      <EventCardModal />
      <YearReviewModal />
      <Show when={screen() === 'game' && !gameState().gameOver}><BottomNav /></Show>
    </div>
  );
}

function GameShell() {
  const profession = () => listProfessions().find(p => p.id === gameState().professionId);
  return (
    <div class="screen">
      <header class="game-header">
        <div class="who">
          <strong>{profession()?.data.title ?? '—'}</strong>
          <span> · age {gameState().ageYears}</span>
        </div>
        <div class="date">{monthLabel(gameState().currentYear, gameState().currentMonth)}</div>
      </header>
      <Switch>
        <Match when={tab() === 'home'}><HomeTab /></Match>
        <Match when={tab() === 'money'}><MoneyTab /></Match>
        <Match when={tab() === 'invest'}><InvestTab /></Match>
        <Match when={tab() === 'assets'}><AssetsTab /></Match>
        <Match when={tab() === 'stats'}><StatsTab /></Match>
      </Switch>
    </div>
  );
}
