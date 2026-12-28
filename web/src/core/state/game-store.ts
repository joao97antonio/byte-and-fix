export type Listener<T> = (state: Readonly<T>) => void;

export class GameStore<T> {
  private state: T | null = null;
  private readonly listeners = new Set<Listener<T>>();

  getState(): Readonly<T> | null {
    return this.state;
  }

  setState(nextState: T): void {
    this.state = nextState;
    this.listeners.forEach((listener) => listener(nextState));
  }

  subscribe(listener: Listener<T>): () => void {
    this.listeners.add(listener);
    if (this.state !== null) listener(this.state);
    return () => this.listeners.delete(listener);
  }
}
