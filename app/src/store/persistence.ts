import { openDB, type IDBPDatabase } from 'idb';
import type { GameEvent } from '../domain/types';

const DB_NAME = 'simlifegame';
const STORE_NAME = 'eventLog';
const DB_VERSION = 1;

let dbPromise: Promise<IDBPDatabase> | null = null;

function getDb(): Promise<IDBPDatabase> {
  if (!dbPromise) {
    dbPromise = openDB(DB_NAME, DB_VERSION, {
      upgrade(db) {
        if (!db.objectStoreNames.contains(STORE_NAME)) {
          db.createObjectStore(STORE_NAME, { keyPath: 'seq', autoIncrement: true });
        }
      },
    });
  }
  return dbPromise;
}

export async function appendEvent(event: GameEvent): Promise<void> {
  const db = await getDb();
  await db.add(STORE_NAME, event);
}

export async function loadAllEvents(): Promise<GameEvent[]> {
  const db = await getDb();
  return db.getAll(STORE_NAME) as Promise<GameEvent[]>;
}

export async function clearEvents(): Promise<void> {
  const db = await getDb();
  await db.clear(STORE_NAME);
}
