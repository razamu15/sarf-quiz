// Measures the parsed site data against the roots already in our lexicon.
//
//   node tools/lexicon-import/compare-with-lexicon.mjs
//
// Our roots were written and checked by hand, so they are the yardstick for the
// rules in bab-rule.mjs and clean-text.mjs: how often the site's bāb, its form
// list and its direct-object sign agree with what we hold. Prints the counts
// and every disagreement. Changes nothing.

import { readFileSync } from 'node:fs';
import { LEXICON } from '../../js/lexicon/lexicon-service.js';
import { PARSED_ROOTS_PATH } from './paths.mjs';

const parsed = JSON.parse(readFileSync(PARSED_ROOTS_PATH, 'utf8')).roots;
const siteByKey = new Map(parsed.map((root) => [root.root.join(''), root]));

const missing = [];
const bab = { same: 0, differs: [], siteHasNone: [] };
const forms = { same: 0, onlyOurs: [], onlySite: [] };
const transitivity = { agrees: 0, siteSaysObjectWeSayNone: [], weSayObjectSiteSilent: 0 };

for (const ours of LEXICON) {
  const key = ours.root.join('');
  const site = siteByKey.get(key);
  if (!site) {
    missing.push(key);
    continue;
  }
  const ourBab = ours.forms.I?.bab;
  const siteFormOne = site.forms.I;
  if (ourBab && siteFormOne) {
    if (siteFormOne.bab === null) bab.siteHasNone.push(`${key} ours ${ourBab} (${siteFormOne.babReason}: ${siteFormOne.transliteration})`);
    else if (siteFormOne.bab === ourBab) bab.same += 1;
    else bab.differs.push(`${key} ours ${ourBab}, site ${siteFormOne.bab} (${siteFormOne.transliteration})`);
  }
  const ourIds = Object.keys(ours.forms);
  const siteIds = Object.keys(site.forms);
  const onlyOurs = ourIds.filter((id) => !siteIds.includes(id));
  const onlySite = siteIds.filter((id) => !ourIds.includes(id));
  if (onlyOurs.length === 0 && onlySite.length === 0) forms.same += 1;
  if (onlyOurs.length > 0) forms.onlyOurs.push(`${key} ${onlyOurs.join(' ')}`);
  if (onlySite.length > 0) forms.onlySite.push(`${key} ${onlySite.join(' ')}`);
  for (const id of ourIds.filter((formId) => siteIds.includes(formId))) {
    const siteSaysObject = site.forms[id].takesDirectObject === true;
    if (siteSaysObject && ours.forms[id].trans) transitivity.agrees += 1;
    if (siteSaysObject && !ours.forms[id].trans) transitivity.siteSaysObjectWeSayNone.push(`${key} ${id}`);
    if (!siteSaysObject && ours.forms[id].trans) transitivity.weSayObjectSiteSilent += 1;
  }
}

const list = (title, items) => console.log(`\n${title}: ${items.length}${items.length ? `\n  ${items.join('\n  ')}` : ''}`);
console.log(`our roots ${LEXICON.length}, found on the site ${LEXICON.length - missing.length}`);
list('not on the site', missing);
console.log(`\nbāb: same ${bab.same}`);
list('bāb differs', bab.differs);
list('bāb: the site prints none', bab.siteHasNone);
console.log(`\nform lists: same ${forms.same}`);
list('forms only we have', forms.onlyOurs);
console.log(`\nforms only the site has: ${forms.onlySite.length} roots`);
console.log(`\ndirect object: site and we both say yes ${transitivity.agrees}; we say yes, site shows no sign ${transitivity.weSayObjectSiteSilent}`);
list('site shows an object, we say intransitive', transitivity.siteSaysObjectWeSayNone);
