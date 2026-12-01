// Entry point: `node run.mjs [options]`. See README.md, or `node run.mjs --help`.

import { main } from './cli.mjs';

process.exitCode = await main(process.argv.slice(2));
