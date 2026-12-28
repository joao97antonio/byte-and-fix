import { createSession } from '../application/use-cases/create-session';
import { GameStore } from '../core/state/game-store';
import { IndexedDbSaveRepository } from '../infrastructure/persistence/indexed-db-save-repository';
import { renderHomeScreen } from '../presentation/screens/home-screen';

export function bootstrap(root: HTMLElement): void {
  const store = new GameStore();
  const saves = new IndexedDbSaveRepository();

  renderHomeScreen(root, {
    onCreateSession: async () => {
      const session = createSession();
      store.setState(session);
      await saves.save(session);
    },
  });
}
