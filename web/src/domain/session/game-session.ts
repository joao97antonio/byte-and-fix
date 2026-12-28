export interface GameSession {
  readonly id: string;
  readonly createdAt: string;
  readonly day: number;
  readonly moneyCents: number;
  readonly reputation: number;
  readonly schemaVersion: number;
}

export const CURRENT_SAVE_VERSION = 1;

export function createEmptySession(now = new Date()): GameSession {
  return {
    id: crypto.randomUUID(),
    createdAt: now.toISOString(),
    day: 1,
    moneyCents: 0,
    reputation: 50,
    schemaVersion: CURRENT_SAVE_VERSION,
  };
}
