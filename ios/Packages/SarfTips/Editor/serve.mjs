// The tip editor's server: node ios/Packages/SarfTips/Editor/serve.mjs [book folder] [port]
//
// Serves the page and reads and writes the tip book. It listens on this Mac only, and writes only the book's own
// files and checked.json. Given another book folder, it keeps that book's checked.json inside it.
import { createHash } from 'node:crypto';
import { readFile, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { extname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { BOOK_FILES } from './shared/places.js';
import { validateBook } from './shared/validate.js';
import { headWords, kindsWithWords, wordsAt } from './words.mjs';

const here = (path) => fileURLToPath(new URL(path, import.meta.url));
const bookFolder = process.argv[2] ? resolve(process.argv[2]) : here('../Sources/SarfTips/Resources/Book');
const port = Number(process.argv[3] ?? 4175);
const CHECKED_FILE = 'checked.json';
const FILES = Object.fromEntries(BOOK_FILES.map((name) => [name, join(bookFolder, name)]));
FILES[CHECKED_FILE] = process.argv[2] ? join(bookFolder, CHECKED_FILE) : here(CHECKED_FILE);

const PAGES = /^\/(page|shared)\/[\w-]+\.(js|css)$/;
const FONTS = /^\/fonts\/(ScheherazadeNew-Regular|Newsreader|Newsreader-Italic)\.ttf$/;
const MIME = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.css': 'text/css; charset=utf-8', '.ttf': 'font/ttf',
};

/** The file behind an address, or null. Nothing outside these four places is served. */
function pageFile(path) {
  if (path === '/') return here('page/index.html');
  if (path === '/tokens.css') return here('../../../../design/midad/tokens.css');
  if (FONTS.test(path)) return here(`../../../Awzan/Resources/Fonts${path.slice('/fonts'.length)}`);
  return PAGES.test(path) ? here(`.${path}`) : null;
}

const versionOf = (text) => createHash('sha256').update(text).digest('hex').slice(0, 16);

/** Every file as it is on disk now: { 'tips.json': { text, version, json } }. */
async function readFiles() {
  const entries = await Promise.all(Object.entries(FILES).map(async ([name, path]) => {
    const text = await readFile(path, 'utf8').catch((error) => {
      if (name === CHECKED_FILE && error.code === 'ENOENT') return '{}\n';
      throw error;
    });
    return [name, { text, version: versionOf(text), json: JSON.parse(text) }];
  }));
  return Object.fromEntries(entries);
}

const each = (files, take) => Object.fromEntries(Object.entries(files).map(([name, file]) => [name, take(file)]));

class Refused extends Error {
  constructor(status, problems) { super(problems.join('\n')); Object.assign(this, { status, problems }); }
}

/**
 * Writes the changed files: { versions: every file's version the page last saw, files: { name: json } }.
 * Refuses when a file changed on disk since, or when the change breaks one of the book's rules.
 */
async function save({ versions, files }) {
  const onDisk = await readFiles();
  for (const name of Object.keys(files)) if (!FILES[name]) throw new Refused(400, [`There is no file called ${name}.`]);
  if (BOOK_FILES.some((name) => onDisk[name].version !== versions[name])) {
    throw new Refused(409, ['The tips changed on disk since this page loaded them.']);
  }
  const before = each(onDisk, (file) => file.json), after = { ...before, ...files };
  const known = new Set(validateBook(before));
  const problems = validateBook(after).filter((problem) => !known.has(problem));
  for (const [id, hash] of Object.entries(after[CHECKED_FILE])) {
    if (!/^[\w-]+$/.test(id) || !/^[0-9a-f]{16}$/.test(hash)) problems.push(`${id} is not a checked tip.`);
  }
  if (problems.length) throw new Refused(422, problems);
  for (const [name, json] of Object.entries(files)) await writeFile(FILES[name], `${JSON.stringify(json, null, 2)}\n`);
  return { versions: each(await readFiles(), (file) => file.version) };
}

async function bodyOf(req) {
  const parts = [];
  for await (const part of req) parts.push(part);
  return JSON.parse(Buffer.concat(parts).toString('utf8'));
}

async function answer(req, url) {
  if (req.method === 'POST' && url.pathname === '/api/save') {
    if (req.headers['content-type'] !== 'application/json') throw new Refused(415, ['Only the page can save.']);
    return save(await bodyOf(req));
  }
  if (url.pathname === '/api/book') {
    const files = await readFiles();
    return { files: each(files, (file) => file.json), versions: each(files, (file) => file.version), headWords, kindsWithWords };
  }
  if (url.pathname === '/api/versions') return { versions: each(await readFiles(), (file) => file.version) };
  if (url.pathname === '/api/words') {
    const { place, facts, skip } = JSON.parse(url.searchParams.get('at'));
    return wordsAt(place, facts, skip);
  }
  return null;
}

createServer(async (req, res) => {
  const send = (status, type, body) => {
    res.writeHead(status, { 'content-type': type, 'cache-control': 'no-store' });
    res.end(body);
  };
  const sendJSON = (status, json) => send(status, 'application/json', JSON.stringify(json));
  try {
    // Another site's page could reach this address by name, so only the two local names are answered.
    if (![`localhost:${port}`, `127.0.0.1:${port}`].includes(req.headers.host)) throw new Refused(403, ['Only this Mac can open the editor.']);
    const url = new URL(req.url, `http://localhost:${port}`);
    const json = await answer(req, url);
    if (json) return sendJSON(200, json);
    const file = pageFile(url.pathname);
    if (!file) return send(404, 'text/plain', 'not found');
    send(200, MIME[extname(file)], await readFile(file));
  } catch (error) {
    if (error instanceof Refused) return sendJSON(error.status, { problems: error.problems });
    console.error(error);
    sendJSON(500, { problems: [error.message] });
  }
}).listen(port, '127.0.0.1', () => console.log(`tip editor on http://localhost:${port}\nbook: ${bookFolder}`));
