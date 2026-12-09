// A seeded stand-in for Math.random, for the dumps that replay it.

/**
 * A seeded stand-in for Math.random (mulberry32): the same fractions in [0, 1)
 * for the same seed, on every run. Imports nothing from js/, so a dump can
 * install it before the quiz modules load.
 *
 * Used by: dump-parse-questions.mjs and dump-produce-questions.mjs, as
 * `Math.random = seededMathRandom(seed)`.
 */
export function seededMathRandom(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6D2B79F5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
