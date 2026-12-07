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

/** The fills a later step writes, one file per lexicon file. Used by: merge.mjs. */
export const fillPath = (lexiconFile) => here(`./fills/${lexiconFile}.json`);

/**
 * Where merge.mjs writes the lexicon and the verification rows, and where it reads
 * the previous run's back from. A preview folder for now, not the lexicon the app reads.
 * Used by: merge.mjs.
 */
export const MERGE_OUTPUT_DIR = here('./merged/');
export const mergedRootsPath = (lexiconFile) => `${MERGE_OUTPUT_DIR}roots/${lexiconFile}.json`;
export const mergedVerificationPath = (lexiconFile) => `${MERGE_OUTPUT_DIR}verification/${lexiconFile}.json`;
export const MERGE_REPORT_PATH = `${MERGE_OUTPUT_DIR}report.json`;

/** One batch of gaps for the fill to work through. Used by: fill-batch.mjs (writes). */
export const fillBatchPath = (lexiconFile, offset) => here(`./fills/batches/${lexiconFile}.${offset}.json`);

/** Where each fill agent leaves the part it filled; fill-combine.mjs joins them. Used by: fill-combine.mjs. */
export const FILL_PARTS_DIR = here('./fills/batches/parts/');
