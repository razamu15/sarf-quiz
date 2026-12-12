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
 * The imported lexicon and its verification rows, one file each per lexicon file. merge.mjs writes
 * them and reads the previous run's back, so a verified row and its value survive a re-run.
 * Used by: merge.mjs, fill-batch.mjs, probe-engines.mjs, export-app-lexicon.mjs.
 */
export const importedRootsPath = (lexiconFile) => here(`../../js/lexicon/imported/${lexiconFile}.json`);
export const verificationPath = (lexiconFile) => here(`../../js/lexicon/verification/${lexiconFile}.json`);

/**
 * The Form I nouns no rule gives, picked by hand from the site's entries.
 *
 *   tool-nouns.json              فتح → مِفْتَاح "key"; a verb with no tool noun is not in it
 *   place-noun-exceptions.json   سجد → مَسْجِد, where the rule gives مَسْجَد
 *
 * Used by: export-app-lexicon.mjs.
 */
export const TOOL_NOUNS_PATH = here('./nouns/tool-nouns.json');
export const PLACE_NOUN_EXCEPTIONS_PATH = here('./nouns/place-noun-exceptions.json');

/** The merge's counts, rebuilt on every run and not in git. Used by: merge.mjs. */
export const MERGE_REPORT_PATH = here('./merged/report.json');

/** The lexicon the iOS app loads: the complete imported forms. Used by: export-app-lexicon.mjs. */
export const APP_LEXICON_PATH = here('../../../ios/Packages/SarfCore/Sources/SarfCore/Resources/lexicon.json');

/** One batch of gaps for the fill to work through. Used by: fill-batch.mjs (writes). */
export const fillBatchPath = (lexiconFile, offset) => here(`./fills/batches/${lexiconFile}.${offset}.json`);

/** Where each fill agent leaves the part it filled; fill-combine.mjs joins them. Used by: fill-combine.mjs. */
export const FILL_PARTS_DIR = here('./fills/batches/parts/');
