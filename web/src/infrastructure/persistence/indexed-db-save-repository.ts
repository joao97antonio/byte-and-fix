import { openDB } from 'idb';
import type { DBSchema } from 'idb';
import type { GameSession } from '../../domain/session/game-session';
import type { SaveRepository } from './save-repository';

interface ByteAndFixDatabase extends DBSchema {
  sessions: {
    key: string;
    value: GameSession;
  };
}

const DATABASE_NAME = 'byte-and-fix';
const DATABASE_VERSION = 1;

export class IndexedDbSaveRepository implements SaveRepository {
  private async database() {
    return openDB<ByteAndFixDatabase>(DATABASE_NAME, DATABASE_VERSION, {
      upgrade(db) {
        if (!db.objectStoreNames.contains('sessions')) {
          db.createObjectStore('sessions', { keyPath: 'id' });
        }
      },
    });
  }

  async save(session: GameSession): Promise<void> {
    const db = await this.database();
    await db.put('sessions', session);
  }

  async load(id: string): Promise<GameSession | undefined> {
    const db = await this.database();
    return db.get('sessions', id);
  }
}
