// The self-contained HTML report: a summary table per model, then one section
// per case with the facts, the wrong answer and every model's explanation side
// by side. No external assets; light and dark follow the system setting.
//
// Model output is untrusted text: everything is escaped before it is placed in
// the page, and the only markup added afterwards is <strong> and <bdi>.
//
// Used by: cli.mjs.

import { caseLines, SYSTEM_PROMPT } from './prompt.mjs';
import { summarize } from './runner.mjs';
import { formatUsd, perMillion } from './cost.mjs';

/** Escape text for placing inside HTML. */
export function escapeHtml(text) {
  return String(text)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

const AR = '؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿';
// One Arabic phrase: Arabic characters, with single spaces allowed between words.
const ARABIC_RUN = new RegExp(`[${AR}](?:[${AR}]|[  ](?=[${AR}]))*`, 'g');

/**
 * Text -> safe HTML: escaped, **bold** turned into <strong>, and each Arabic
 * phrase wrapped in its own right-to-left <bdi> so its vowels and punctuation
 * stay in order inside English sentences.
 */
export function renderRich(text) {
  return escapeHtml(text)
    .replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>')
    .replace(ARABIC_RUN, (run) => `<bdi class="ar" dir="rtl">${run}</bdi>`);
}

const seconds = (ms) => (ms == null ? 'missing' : `${(ms / 1000).toFixed(1)} s`);
const tokens = (n) => (n == null ? 'missing' : String(Math.round(n)));

function totalCell(row) {
  if (row.totalUsd == null) return row.ok ? 'missing' : '—';
  const extra = row.costUnknownCount ? ` (+${row.costUnknownCount} unknown)` : '';
  return `${formatUsd(row.totalUsd)}${extra}`;
}

function summaryTable(models, results, dryRun) {
  const rows = summarize(models, results);
  const body = rows.map((r) => `<tr>
    <th scope="row">${escapeHtml(r.modelId)}</th>
    <td>${dryRun ? '—' : `${r.ok} / ${r.runs}`}</td>
    <td>${dryRun ? '—' : r.failures}</td>
    <td>${dryRun ? '—' : seconds(r.avgLatencyMs)}</td>
    <td>${dryRun ? '—' : totalCell(r)}</td>
    <td>${dryRun ? '—' : formatUsd(r.usdPerExplanation)}</td>
    <td>${dryRun ? '—' : `${tokens(r.avgPromptTokens)} / ${tokens(r.avgCompletionTokens)}`}</td>
    <td>${dryRun ? '—' : `${r.rightWordExact} / ${r.ok}`}</td>
    <td>${dryRun ? '—' : `${r.withUnknownArabic} / ${r.ok}`}</td>
  </tr>`).join('\n');
  return `<table class="summary">
  <thead><tr>
    <th>Model</th><th>Answered</th><th>Failures</th><th>Avg latency</th><th>Total cost</th>
    <th>Cost per explanation</th><th>Avg tokens in / out</th>
    <th>Right word exact*</th><th>Possible invented Arabic*</th>
  </tr></thead>
  <tbody>${body}</tbody>
</table>
<p class="note">* Rough heuristics, not verdicts. "Right word exact" counts answers containing the word being explained with the same code points. "Possible invented Arabic" counts answers with an Arabic word whose letters are not part of any Arabic the case supplied. Read the Arabic yourself.</p>`;
}

function flagsHtml(flags) {
  if (!flags) return '';
  const right = {
    exact: 'contains the exact word as supplied',
    reordered: 'contains the word, but with the marks in a different order',
    'different-vowels': 'contains the word\'s letters with different vowels',
    absent: 'does not contain the word',
  }[flags.rightWord];
  const unknown = flags.unknownArabic.length
    ? `possible invention: ${flags.unknownArabic.map((w) => `<bdi class="ar" dir="rtl">${escapeHtml(w)}</bdi>`).join(' ')}`
    : 'no Arabic word outside the supplied facts';
  return `<p class="flags">Rough hints: ${right}; ${unknown}.</p>`;
}

function answerCard(model, result, dryRun) {
  const head = `<header><strong>${escapeHtml(model.id)}</strong></header>`;
  if (dryRun) return `<article class="card">${head}<p class="placeholder">Dry run: no request was made.</p></article>`;
  if (result.status === 'failed') {
    return `<article class="card failed">${head}<p class="error">Failed: ${escapeHtml(result.error)}</p></article>`;
  }
  const u = result.usage;
  const stats = [
    seconds(result.latencyMs),
    `${tokens(u?.promptTokens)} in / ${tokens(u?.completionTokens)} out`,
    formatUsd(result.cost.usd),
  ].join(' · ');
  return `<article class="card">${head}<p class="stats">${stats}</p>
<div class="answer" dir="auto">${renderRich(result.text)}</div>${flagsHtml(result.flags)}</article>`;
}

function caseSection(c, index, models, results, dryRun) {
  const facts = caseLines(c)
    .map(([label, value]) => `<dt>${escapeHtml(label)}</dt><dd dir="auto">${renderRich(value)}</dd>`)
    .join('\n');
  const cards = models.map((m) => answerCard(m, results.find((r) => r.caseId === c.id && r.modelId === m.id), dryRun)).join('\n');
  return `<section class="case" id="case-${escapeHtml(c.id)}">
  <h2>${index + 1}. ${renderRich(c.title)} <span class="kind">${escapeHtml(c.question.category)}</span></h2>
  <details open><summary>Facts given to the models</summary><dl class="facts">${facts}</dl></details>
  <div class="answers">${cards}</div>
</section>`;
}

const CSS = `
:root { color-scheme: light dark; --bg:#fbfaf7; --fg:#1d1d1b; --muted:#6b6a64; --card:#ffffff; --line:#dedbd2; --accent:#1f6f5c; --bad:#a1362a; }
@media (prefers-color-scheme: dark) { :root { --bg:#161715; --fg:#ecebe6; --muted:#9a998f; --card:#1f201d; --line:#34352f; --accent:#6cc4ad; --bad:#e58a7d; } }
* { box-sizing: border-box; }
body { margin:0; padding:24px 16px 64px; background:var(--bg); color:var(--fg); font:16px/1.6 system-ui,-apple-system,"Segoe UI",sans-serif; }
main { max-width:1200px; margin:0 auto; }
h1 { margin:0 0 4px; font-size:1.6rem; } h2 { font-size:1.15rem; margin:0 0 8px; }
.meta,.note,.stats { color:var(--muted); font-size:.9rem; }
.ar { font-family:"SF Arabic","Geeza Pro","Noto Naskh Arabic","Amiri","Scheherazade New","Traditional Arabic","Arial",serif; font-size:1.3em; line-height:2; }
table.summary { width:100%; border-collapse:collapse; margin:16px 0 4px; font-size:.92rem; display:block; overflow-x:auto; }
table.summary th,table.summary td { padding:6px 10px; border-bottom:1px solid var(--line); text-align:left; white-space:nowrap; }
.case { margin-top:36px; padding-top:16px; border-top:2px solid var(--line); }
.kind { font-size:.75rem; color:var(--muted); border:1px solid var(--line); border-radius:99px; padding:1px 8px; margin-inline-start:6px; }
.facts { display:grid; grid-template-columns:max-content 1fr; gap:2px 16px; margin:8px 0 16px; padding:12px 14px; background:var(--card); border:1px solid var(--line); border-radius:10px; }
.facts dt { color:var(--muted); font-size:.85rem; } .facts dd { margin:0; }
.answers { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,300px),1fr)); gap:12px; }
.card { background:var(--card); border:1px solid var(--line); border-radius:10px; padding:12px 14px; }
.card.failed { border-color:var(--bad); } .error { color:var(--bad); } .placeholder { color:var(--muted); font-style:italic; }
.answer { white-space:pre-wrap; line-height:1.9; }
.flags { margin:10px 0 0; font-size:.82rem; color:var(--muted); }
details summary { cursor:pointer; color:var(--accent); }
pre { white-space:pre-wrap; background:var(--card); border:1px solid var(--line); border-radius:10px; padding:12px; }
@media (max-width: 560px) { .facts { grid-template-columns:1fr; } }
`;

/**
 * The whole report as one HTML string.
 *
 * `meta` is {timestamp, dryRun, maxTokens, temperature, prices: Map id -> {promptPerToken, completionPerToken}|null}.
 */
export function buildReport({ cases, models, results, meta }) {
  const priceLine = models.map((m) => {
    const p = meta.prices?.get(m.id);
    const price = p ? `$${perMillion(p.promptPerToken).toFixed(3)} in / $${perMillion(p.completionPerToken).toFixed(3)} out per M tokens` : (meta.dryRun ? 'not fetched (dry run)' : 'price not listed');
    return `<li>${escapeHtml(m.id)}: ${escapeHtml(price)}</li>`;
  }).join('');
  return `<!doctype html>
<html lang="en" dir="ltr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>AI Explain model comparison</title><style>${CSS}</style></head>
<body><main>
<h1>AI Explain model comparison${meta.dryRun ? ' (dry run)' : ''}</h1>
<p class="meta">${escapeHtml(meta.timestamp)} · ${cases.length} cases · ${models.length} models · temperature ${meta.temperature} · max ${meta.maxTokens} tokens</p>
${summaryTable(models, results, meta.dryRun)}
<details><summary>Prices used and the system prompt</summary><ul>${priceLine}</ul><pre dir="auto">${escapeHtml(SYSTEM_PROMPT)}</pre></details>
${cases.map((c, i) => caseSection(c, i, models, results, meta.dryRun)).join('\n')}
</main></body></html>`;
}
