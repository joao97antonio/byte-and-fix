import { describe, expect, it } from 'vitest';
import { parseContentEntry } from './content-schema';

describe('parseContentEntry', () => {
  it('validates and applies defaults to content entries', () => {
    expect(parseContentEntry({ id: 'case-001', name: 'No power' })).toEqual({
      id: 'case-001',
      name: 'No power',
      description: '',
    });
  });

  it('rejects entries without an identifier', () => {
    expect(() => parseContentEntry({ name: 'No power' })).toThrow();
  });
});
