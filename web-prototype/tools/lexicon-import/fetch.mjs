// Downloads the Hans Wehr data file that hanswehr.app serves, when it has changed.
//
//   node tools/lexicon-import/fetch.mjs
//
// The site publishes a small manifest beside the data, with the data's sha256.
// This reads the manifest, and downloads the data only if no copy with that sha
// is in source/ yet. One request when nothing changed, two when something did.
//
// Writes source/manifest.json and source/hans-wehr.<sha8>.json. Neither is in git.

import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, writeFileSync } from 'node:fs';
import { SOURCE_DIR, sourceDataPath, MANIFEST_PATH } from './paths.mjs';

const SITE = 'https://hanswehr.app';
const MANIFEST_URL = `${SITE}/data/data-manifest.json`;
const DATA_URL = `${SITE}/data/hans_wehr_data.json`;

async function get(url) {
  const response = await fetch(url, { headers: { 'user-agent': 'lexicon-import' } });
  if (!response.ok) throw new Error(`fetch: ${url} answered ${response.status}`);
  return Buffer.from(await response.arrayBuffer());
}

const manifest = JSON.parse((await get(MANIFEST_URL)).toString('utf8'));
// A manifest with no sha can't name a file or prove a download, so stop here.
if (typeof manifest.sha256 !== 'string') throw new Error('fetch: the manifest has no sha256');

mkdirSync(SOURCE_DIR, { recursive: true });
const dataPath = sourceDataPath(manifest.sha256);

if (existsSync(dataPath)) {
  console.log(`unchanged: ${manifest.version} ${manifest.sha256.slice(0, 8)} is already in source/`);
} else {
  const data = await get(DATA_URL);
  const actual = createHash('sha256').update(data).digest('hex');
  // The data file and the manifest are published separately, and can be out of step.
  if (actual !== manifest.sha256) {
    throw new Error(`fetch: the data hashes to ${actual}, but the manifest says ${manifest.sha256}`);
  }
  writeFileSync(dataPath, data);
  console.log(`downloaded: ${manifest.version} ${manifest.sha256.slice(0, 8)}, ${data.length} bytes, `
    + `${manifest.entries} entries`);
}
writeFileSync(MANIFEST_PATH, `${JSON.stringify(manifest, null, 1)}\n`);
