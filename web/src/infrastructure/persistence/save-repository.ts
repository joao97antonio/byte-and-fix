import type { GameSession } from '../../domain/session/game-session';

export interface SaveRepository {
  save(session: GameSession): Promise<void>;
  load(id: string): Promise<GameSession | undefined>;
}
