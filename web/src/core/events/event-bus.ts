export type EventMap = Record<string, unknown>;
export type EventHandler<T> = (payload: T) => void;

export class EventBus<Events extends EventMap> {
  private readonly handlers = new Map<keyof Events, Set<EventHandler<never>>>();

  on<K extends keyof Events>(event: K, handler: EventHandler<Events[K]>): () => void {
    const listeners = this.handlers.get(event) ?? new Set<EventHandler<never>>();
    listeners.add(handler as EventHandler<never>);
    this.handlers.set(event, listeners);

    return () => {
      listeners.delete(handler as EventHandler<never>);
      if (listeners.size === 0) this.handlers.delete(event);
    };
  }

  emit<K extends keyof Events>(event: K, payload: Events[K]): void {
    this.handlers.get(event)?.forEach((handler) => handler(payload));
  }

  clear(): void {
    this.handlers.clear();
  }
}
