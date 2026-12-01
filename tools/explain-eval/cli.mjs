// The command line: argument handling and the three modes (--list-models,
// --dry-run, a real run). run.mjs is a one-line wrapper around main().
//
// Used by: run.mjs, and test/cli.test.mjs (which injects its own fetch and
// output folder so no network or real folder is touched).

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import { buildCases } from './cases.mjs';
import { SYSTEM_PROMPT, caseMessage } from './prompt.mjs';
import { loadKey, fetchModelList, complete } from './openrouter.mjs';
import { priceFromListing, perMillion, formatUsd } from './cost.mjs';
import { runEval, summarize, DEFAULTS } from './runner.mjs';
import { buildReport } from './report.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));

const HELP = `Usage: node run.mjs [options]
  --list-models [filter]   print the public model list (id, context, price per million tokens)
  --dry-run                no requests: print the first two prompts and write a placeholder report
  --cases N                use only the first N cases
  --models a,b             use only these model ids (any id works, not just ones in models.json)
  --concurrency N          requests in flight at once (default ${DEFAULTS.concurrency})
  --out-dir DIR            where to write the report (default: out/ next to this file)
  --help`;

/** Read argv into options. Throws a plain-English Error on a bad flag. */
export function parseArgs(argv) {
  const opts = { listModels: false, filter: '', dryRun: false, cases: null, models: null, concurrency: null, outDir: null, help: false };
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    const value = () => {
      if (i + 1 >= argv.length || argv[i + 1].startsWith('--')) throw new Error(`${arg} needs a value`);
      return argv[++i];
    };
    if (arg === '--list-models') {
      opts.listModels = true;
      if (i + 1 < argv.length && !argv[i + 1].startsWith('--')) opts.filter = argv[++i];
    } else if (arg === '--dry-run') opts.dryRun = true;
    else if (arg === '--help' || arg === '-h') opts.help = true;
    else if (arg === '--cases') opts.cases = positiveInt(arg, value());
    else if (arg === '--concurrency') opts.concurrency = positiveInt(arg, value());
    else if (arg === '--models') opts.models = value().split(',').map((s) => s.trim()).filter(Boolean);
    else if (arg === '--out-dir') opts.outDir = value();
    else throw new Error(`unknown option ${arg}\n${HELP}`);
  }
  return opts;
}

function positiveInt(flag, text) {
  const n = Number(text);
  if (!Number.isInteger(n) || n < 1) throw new Error(`${flag} needs a whole number of 1 or more, got "${text}"`);
  return n;
}

/** models.json as an array of {id, note, maxTokens?, body?}. */
export function loadModels(path) {
  const models = JSON.parse(readFileSync(path, 'utf8'));
  if (!Array.isArray(models) || models.some((m) => typeof m?.id !== 'string')) {
    throw new Error('models.json must be an array of {"id": "...", "note": "..."} objects');
  }
  return models;
}

/** The lines printed by --list-models. */
export function modelListLines(models, filter) {
  const needle = filter.toLowerCase();
  const rows = models
    .filter((m) => m.architecture?.output_modalities?.includes('text'))
    .filter((m) => !needle || m.id.toLowerCase().includes(needle) || (m.name ?? '').toLowerCase().includes(needle))
    .sort((a, b) => (a.id < b.id ? -1 : 1));
  const money = (n) => (n == null ? 'varies' : n.toFixed(3));
  const lines = rows.map((m) => {
    const p = priceFromListing(m);
    const ctx = Number.isFinite(m.context_length) ? String(m.context_length) : 'missing';
    return [m.id, ctx, money(perMillion(p?.promptPerToken)), money(perMillion(p?.completionPerToken))];
  });
  const width = Math.max(...lines.map((l) => l[0].length), 5);
  const fmt = (l) => `${l[0].padEnd(width)}  ${l[1].padStart(9)}  ${l[2].padStart(10)}  ${l[3].padStart(10)}`;
  return [fmt(['model id', 'context', '$/M in', '$/M out']), ...lines.map(fmt), `${lines.length} models`];
}

const NO_KEY_MESSAGE = `No OpenRouter API key found. Put it in tools/explain-eval/.env as a line
OPENROUTER_API_KEY=your-key (copy .env.example to .env), or set the OPENROUTER_API_KEY
environment variable, then run again. To check the whole pipeline without a key, run
"node run.mjs --dry-run".`;

/**
 * Run the tool. Returns the process exit code. Everything it touches that
 * could vary (environment, network, output folder, clock, output) is injectable.
 */
export async function main(argv, io = {}) {
  const {
    env = process.env, log = console.log, err = console.error, fetchImpl = fetch,
    completeFn = complete, now = () => new Date(), dir = HERE,
  } = io;
  let opts;
  try { opts = parseArgs(argv); } catch (e) { err(e.message); return 1; }
  if (opts.help) { log(HELP); return 0; }

  if (opts.listModels) {
    try {
      modelListLines(await fetchModelList(fetchImpl), opts.filter).forEach((l) => log(l));
      return 0;
    } catch (e) { err(`Could not fetch the model list: ${e.message}`); return 1; }
  }

  let models;
  try {
    models = loadModels(join(dir, 'models.json'));
    if (opts.models) models = opts.models.map((id) => models.find((m) => m.id === id) ?? { id, note: 'not in models.json' });
  } catch (e) { err(e.message); return 1; }
  let cases = buildCases();
  if (opts.cases) cases = cases.slice(0, opts.cases);

  const key = opts.dryRun ? null : loadKey(env, join(dir, '.env'));
  if (!opts.dryRun && !key) { err(NO_KEY_MESSAGE); return 1; }

  const prices = new Map();
  if (!opts.dryRun) {
    try {
      const listing = await fetchModelList(fetchImpl);
      const unknown = models.filter((m) => !listing.some((l) => l.id === m.id));
      if (unknown.length) {
        err(`These model ids are not in OpenRouter's public list: ${unknown.map((m) => m.id).join(', ')}\nCheck them with: node run.mjs --list-models <word>`);
        return 1;
      }
      for (const m of models) prices.set(m.id, priceFromListing(listing.find((l) => l.id === m.id)));
    } catch (e) {
      err(`Warning: could not fetch prices (${e.message}); costs will be recorded as missing.`);
    }
  } else {
    for (const c of cases.slice(0, 2)) log(`--- SYSTEM ---\n${SYSTEM_PROMPT}\n--- USER (${c.id}) ---\n${caseMessage(c)}\n`);
  }

  const options = { dryRun: opts.dryRun, concurrency: opts.concurrency ?? DEFAULTS.concurrency, maxTokens: DEFAULTS.maxTokens };
  const results = await runEval({
    cases, models, prices, key, options, completeFn,
    onProgress: (done, total, r) => { if (!opts.dryRun) log(`[${done}/${total}] ${r.modelId} ${r.caseId}: ${r.status}`); },
  });

  const stamp = now().toISOString().replace(/[:.]/g, '-');
  const outDir = opts.outDir ?? join(dir, 'out');
  mkdirSync(outDir, { recursive: true });
  const meta = { timestamp: now().toISOString(), dryRun: opts.dryRun, maxTokens: options.maxTokens, temperature: DEFAULTS.temperature, prices };
  const reportPath = join(outDir, `report-${stamp}.html`);
  const resultsPath = join(outDir, `results-${stamp}.json`);
  writeFileSync(reportPath, buildReport({ cases, models, results, meta }));
  writeFileSync(resultsPath, JSON.stringify({
    meta: { ...meta, prices: Object.fromEntries(prices) }, systemPrompt: SYSTEM_PROMPT,
    models, cases, results,
  }, null, 2));

  log(`\nReport:  ${reportPath}\nRaw:     ${resultsPath}`);
  if (!opts.dryRun) {
    for (const s of summarize(models, results)) {
      log(`${s.modelId}: ${s.ok}/${s.runs} answered, total ${formatUsd(s.totalUsd)}`);
    }
  }
  const allFailed = !opts.dryRun && results.length > 0 && results.every((r) => r.status === 'failed');
  return allFailed ? 2 : 0;
}
