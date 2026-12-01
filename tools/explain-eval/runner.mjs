// Runs every case against every model and returns one result record per pair.
//
// A result is:
//   { caseId, modelId, status: 'ok' | 'failed' | 'dry-run', text, error,
//     latencyMs, attempts, usage, finishReason, cost: {usd, missing}, flags }
// A figure that was not available is null, never 0.
//
// Used by: cli.mjs.

import { messagesFor } from './prompt.mjs';
import { complete } from './openrouter.mjs';
import { costOf } from './cost.mjs';
import { sanityFlags } from './sanity.mjs';

export const DEFAULTS = Object.freeze({ maxTokens: 700, temperature: 0.2, concurrency: 4 });

/** The result record for one (case, model) pair. */
function recordFor(c, model, status, fields) {
  return {
    caseId: c.id, modelId: model.id, status,
    text: null, error: null, latencyMs: null, attempts: 0, usage: null, finishReason: null,
    cost: { usd: null, missing: ['not run'] }, flags: null,
    ...fields,
  };
}

/** Run one pair: a real request, or a placeholder when dryRun. */
async function runOne({ c, model, price, key, options, completeFn }) {
  if (options.dryRun) return recordFor(c, model, 'dry-run', {});
  const reply = await completeFn({
    key, model: model.id, messages: messagesFor(c),
    maxTokens: model.maxTokens ?? options.maxTokens ?? DEFAULTS.maxTokens,
    temperature: DEFAULTS.temperature,
    body: model.body ?? {},
  });
  const cost = costOf(reply.usage, price);
  return recordFor(c, model, reply.ok ? 'ok' : 'failed', {
    text: reply.ok ? reply.text : null,
    error: reply.ok ? null : reply.error,
    latencyMs: reply.latencyMs, attempts: reply.attempts,
    usage: reply.usage, finishReason: reply.finishReason,
    cost,
    flags: reply.ok ? sanityFlags(reply.text, c) : null,
  });
}

/**
 * Every case x model, with at most `options.concurrency` requests in flight.
 * Results come back in case order, then model order.
 *
 * `prices` maps model id -> {promptPerToken, completionPerToken} or null.
 * `completeFn` is injectable so tests need no network.
 */
export async function runEval({
  cases, models, prices = new Map(), key = null, options = {}, completeFn = complete, onProgress = () => {},
}) {
  const tasks = cases.flatMap((c) => models.map((model) => ({ c, model })));
  const results = new Array(tasks.length);
  const workers = Math.max(1, options.concurrency ?? DEFAULTS.concurrency);
  let next = 0;
  let done = 0;

  async function worker() {
    while (next < tasks.length) {
      const index = next++;
      const { c, model } = tasks[index];
      results[index] = await runOne({
        c, model, price: prices.get(model.id) ?? null, key, options: { ...DEFAULTS, ...options }, completeFn,
      });
      onProgress(++done, tasks.length, results[index]);
    }
  }
  await Promise.all(Array.from({ length: Math.min(workers, tasks.length) }, worker));
  return results;
}

/**
 * Per-model totals for the report's summary table. A cost total counts only
 * answers whose cost is known and says how many were unknown.
 */
export function summarize(models, results) {
  return models.map((model) => {
    const mine = results.filter((r) => r.modelId === model.id);
    const ok = mine.filter((r) => r.status === 'ok');
    const known = ok.filter((r) => r.cost.usd != null);
    const sum = (rows, pick) => rows.reduce((total, r) => total + pick(r), 0);
    // Average over the answers that HAVE the figure; null when none do.
    const avgOf = (pick) => {
      const values = ok.map(pick).filter(Number.isFinite);
      return values.length ? values.reduce((a, b) => a + b, 0) / values.length : null;
    };
    const withLatency = ok.filter((r) => Number.isFinite(r.latencyMs));
    return {
      modelId: model.id,
      runs: mine.length,
      ok: ok.length,
      failures: mine.filter((r) => r.status === 'failed').length,
      avgLatencyMs: withLatency.length ? sum(withLatency, (r) => r.latencyMs) / withLatency.length : null,
      totalUsd: known.length ? sum(known, (r) => r.cost.usd) : null,
      costKnownCount: known.length,
      costUnknownCount: ok.length - known.length,
      usdPerExplanation: known.length ? sum(known, (r) => r.cost.usd) / known.length : null,
      avgPromptTokens: avgOf((r) => r.usage?.promptTokens),
      avgCompletionTokens: avgOf((r) => r.usage?.completionTokens),
      rightWordExact: ok.filter((r) => r.flags?.rightWord === 'exact').length,
      withUnknownArabic: ok.filter((r) => r.flags?.unknownArabic.length).length,
    };
  });
}
