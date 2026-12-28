import { describe, expect, it } from 'vitest';
import { createEmptySession } from './game-session';

describe('createEmptySession', () => {
  it('creates a valid new game session with initial values', () => {
    const now = new Date('2026-12-28T12:00:00.000Z');
    const session = createEmptySession(now);

    expect(session.id).toBeTruthy();
    expect(session.createdAt).toBe(now.toISOString());
    expect(session.day).toBe(1);
    expect(session.moneyCents).toBe(0);
    expect(session.reputation).toBe(50);
    expect(session.schemaVersion).toBe(1);
  });
});
