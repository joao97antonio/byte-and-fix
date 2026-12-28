import { createEmptySession, type GameSession } from '../../domain/session/game-session';

export function createSession(): GameSession {
  return createEmptySession();
}
