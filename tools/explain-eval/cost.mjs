// Cost arithmetic. OpenRouter lists prices in US dollars per TOKEN; this file
// turns a response's token counts into dollars, and says "missing" when a price
// or a count is not there instead of calling it zero.
//
// Used by: runner.mjs (cost of each answer), report.mjs (totals), cli.mjs
// (--list-models prints prices per million tokens).

/**
 * The listed prices of one model from the public list, as numbers per token.
 * Null when the listing has no usable price. A negative price (OpenRouter's
 * marker for "varies") counts as unusable; a listed 0 is a real free price.
 */
export function priceFromListing(model) {
  if (!model?.pricing) return null;
  const prompt = Number(model.pricing.prompt);
  const completion = Number(model.pricing.completion);
  const usable = (n) => Number.isFinite(n) && n >= 0;
  if (!usable(prompt) || !usable(completion)) return null;
  return { promptPerToken: prompt, completionPerToken: completion };
}

/** Dollars per million tokens, for display. Null stays null. */
export const perMillion = (perToken) => (perToken == null ? null : perToken * 1e6);

/**
 * Cost of one answer: {usd, missing}. `missing` lists what was not available
 * ('price', 'promptTokens', 'completionTokens'); when it is not empty, `usd` is null.
 */
export function costOf(usage, price) {
  const missing = [];
  if (!price) missing.push('price');
  if (!Number.isFinite(usage?.promptTokens)) missing.push('promptTokens');
  if (!Number.isFinite(usage?.completionTokens)) missing.push('completionTokens');
  if (missing.length) return { usd: null, missing };
  const usd = usage.promptTokens * price.promptPerToken + usage.completionTokens * price.completionPerToken;
  return { usd, missing: [] };
}

/** "$0.00123", or "missing" for null. */
export function formatUsd(usd) {
  if (usd == null) return 'missing';
  return `$${usd < 0.01 ? usd.toFixed(5) : usd.toFixed(4)}`;
}
