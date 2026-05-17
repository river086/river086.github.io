import { render } from 'solid-js/web';
import App from './App';
import { initStore } from './store/game-store';
import './styles.css';

const root = document.getElementById('root');
if (!root) throw new Error('#root element not found in index.html');

// Replay the event log before first render. If IndexedDB is unavailable
// (private mode, blocked storage), fall back to a fresh game so the UI
// still mounts.
async function boot(): Promise<void> {
  try {
    await initStore();
  } catch (err) {
    console.error('Saved game replay failed; starting fresh.', err);
  }
  render(() => <App />, root!);
}

void boot();
