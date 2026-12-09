// A seeded source of odd whole numbers below 2^32, for the dumps that write down every number Math.random hands out.

/**
 * Mulberry32: the same odd numbers below 2^32 for the same seed, on every run.
 * A dump writes each number down and answers Math.random with number / 2^32.
 *
 * Used by: dump-derived-questions.mjs (its lines, give-ups and entries) and
 * dump-from-meaning-questions.mjs (its Math.random).
 */
export function seededOddNumbers(seed) {
  let state = seed;
  return () => {
    state = (state + 0x6d2b79f5) | 0;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) | 1) >>> 0;
  };
}
