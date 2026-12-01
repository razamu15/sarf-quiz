// The OpenRouter client: key loading, the public model list, one completion
// with retry and timeout. The key is only ever put in the Authorization header;
// it is never printed, logged or written to a file.
//
// Used by: cli.mjs (key, model list), runner.mjs (completions).

import { readFileSync, existsSync } from 'node:fs';

export const API_BASE = 'https://openrouter.ai/api/v1';

/**
 * The API key from the OPENROUTER_API_KEY environment variable, else from a
 * `KEY=value` line in the .env file. Null when neither has one.
 */
export function loadKey(env, envFilePath) {
  if (env.OPENROUTER_API_KEY?.trim()) return env.OPENROUTER_API_KEY.trim();
  if (!envFilePath || !existsSync(envFilePath)) return null;
  for (const line of readFileSync(envFilePath, 'utf8').split(/\r?\n/)) {
    const match = line.match(/^\s*(?:export\s+)?OPENROUTER_API_KEY\s*=\s*(.*)$/);
    if (!match) continue;
    const value = match[1].trim().replace(/^(['"])(.*)\1$/, '$2');
    if (value) return value;
  }
  return null;
}

/** The public model list (no key needed): an array of model objects. */
export async function fetchModelList(fetchImpl = fetch) {
  const res = await fetchImpl(`${API_BASE}/models`, { headers: { Accept: 'application/json' } });
  if (!res.ok) throw new Error(`model list request failed: HTTP ${res.status}`);
  const body = await res.json();
  if (!Array.isArray(body?.data)) throw new Error('model list had no "data" array');
  return body.data;
}

const defaultSleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

/** Wait before retry number `attempt` (0-based): Retry-After if sent, else 1s, 2s, 4s, with a little jitter. */
export function backoffMs(attempt, retryAfterHeader) {
  const seconds = Number(retryAfterHeader);
  if (Number.isFinite(seconds) && seconds > 0) return Math.min(seconds * 1000, 30000);
  return 1000 * 2 ** attempt + Math.floor(Math.random() * 250);
}

/** The text of the first choice, or null. */
function replyText(body) {
  const content = body?.choices?.[0]?.message?.content;
  if (typeof content === 'string') return content;
  if (Array.isArray(content)) return content.map((part) => part?.text ?? '').join('');
  return null;
}

/** Usage block normalised to our names; null when the response carried none. */
export function readUsage(body) {
  const u = body?.usage;
  if (!u) return null;
  return {
    promptTokens: Number.isFinite(u.prompt_tokens) ? u.prompt_tokens : null,
    completionTokens: Number.isFinite(u.completion_tokens) ? u.completion_tokens : null,
    totalTokens: Number.isFinite(u.total_tokens) ? u.total_tokens : null,
    reportedCost: Number.isFinite(u.cost) ? u.cost : null,
  };
}

/**
 * One chat completion, with a per-request timeout and retries on 429, 5xx,
 * network errors and timeouts. Always resolves: {ok:false, error} on failure.
 *
 * `body` is merged into the request (a model's own extra settings from models.json).
 */
export async function complete({
  key, model, messages, maxTokens, temperature = 0.2, body = {},
  timeoutMs = 90000, retries = 3, fetchImpl = fetch, sleep = defaultSleep,
}) {
  const scrub = (text) => String(text).split(key).join('[key]');
  let lastError = 'no attempt made';
  for (let attempt = 0; attempt <= retries; attempt++) {
    const started = Date.now();
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    let retryAfter = null;
    try {
      const res = await fetchImpl(`${API_BASE}/chat/completions`, {
        method: 'POST',
        signal: controller.signal,
        headers: {
          Authorization: `Bearer ${key}`,
          'Content-Type': 'application/json',
          'X-Title': 'explain-eval',
        },
        body: JSON.stringify({ ...body, model, messages, temperature, max_tokens: maxTokens }),
      });
      const latencyMs = Date.now() - started;
      retryAfter = res.headers?.get?.('retry-after') ?? null;
      const json = await res.json().catch(() => null);
      const upstream = json?.error;
      const code = upstream?.code ?? res.status;
      if (res.ok && !upstream) {
        const text = replyText(json);
        const finishReason = json?.choices?.[0]?.finish_reason ?? null;
        if (!text?.trim()) {
          return { ok: false, error: `empty reply (finish_reason: ${finishReason ?? 'unknown'})`, latencyMs, attempts: attempt + 1, usage: readUsage(json), finishReason };
        }
        return { ok: true, text, latencyMs, attempts: attempt + 1, usage: readUsage(json), finishReason };
      }
      lastError = scrub(`HTTP ${res.status}: ${upstream?.message ?? 'request failed'}`);
      const retryable = code === 429 || Number(code) >= 500;
      if (!retryable) return { ok: false, error: lastError, latencyMs, attempts: attempt + 1, usage: null, finishReason: null };
    } catch (err) {
      lastError = scrub(err?.name === 'AbortError' ? `timed out after ${timeoutMs} ms` : `network error: ${err?.message ?? err}`);
    } finally {
      clearTimeout(timer);
    }
    if (attempt < retries) await sleep(backoffMs(attempt, retryAfter));
  }
  return { ok: false, error: `${lastError} (gave up after ${retries + 1} attempts)`, latencyMs: null, attempts: retries + 1, usage: null, finishReason: null };
}
