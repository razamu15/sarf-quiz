// Where the import scripts keep their files.

import { fileURLToPath } from 'node:url';

const here = (relative) => fileURLToPath(new URL(relative, import.meta.url));

/** The site's files, untouched. Used by: fetch.mjs, parse.mjs. */
export const SOURCE_DIR = here('./source/');
export const MANIFEST_PATH = here('./source/manifest.json');

/** The data file for one manifest sha. Used by: fetch.mjs (writes), parse.mjs (reads). */
export const sourceDataPath = (sha256) => here(`./source/hans-wehr.${sha256.slice(0, 8)}.json`);

/** What parse.mjs writes. Used by: parse.mjs, compare-with-lexicon.mjs. */
export const PARSED_DIR = here('./parsed/');
export const PARSED_ROOTS_PATH = here('./parsed/roots.json');
export const SKIPPED_PATH = here('./parsed/skipped.json');
