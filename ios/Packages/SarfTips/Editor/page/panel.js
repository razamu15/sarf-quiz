// The panel beside the matrix: the mistake, the kind of word, real words, the tip, and what can be done with it.

import { axesStillOpen } from '../shared/axes.js';
import { join, removeTip, split, tipsOf, useTip } from '../shared/book.js';
import { factsAt, isSplit, isTip, isUnreached, mirrorOf, squareAt, tableOf } from '../shared/places.js';
import { h } from './dom.js';
import { drawInside } from './inside.js';
import { AXES, kindName, mistake } from './labels.js';
import { drawMirrorChoice, placesToChange, splitToJoin, stepsTo } from './open-box.js';
import { drawPicker } from './picker.js';
import { commit, currentCell, go, redraw, store } from './store.js';
import { drawFields, drawFoot } from './tip-form.js';
import { drawWords } from './words.js';

const hasWords = (axis, value, facts) => {
  const kinds = Object.entries(store.kindsWithWords).filter(([tense]) => !facts.tense || tense === facts.tense).map(([, kind]) => kind[axis]);
  return !kinds[0] || kinds.some((values) => values.includes(value));
};

/** Saves a change to which tip a box has. A tip left with no box goes from the book, and the notice says so. */
async function change(book, label) {
  const gone = tipsOf(store.book).length - tipsOf(book).length;
  const note = gone > 0 ? `. ${gone === 1 ? '1 tip' : `${gone} tips`} nothing else used went with it` : '';
  if (await commit({ book }, label + note)) go(store.place);
}

const toggle = (name) => () => { store.choices = { mirror: store.choices.mirror, [name]: !store.choices[name] }; redraw(); };

/** Which tip a box has, as opposed to what the tip says. */
function drawTools() {
  const { place, book, choices } = store, cell = currentCell(), steps = stepsTo(place);
  const facts = factsAt(book, place);
  const axes = axesStillOpen(facts).filter((axis) => axis !== 'pronoun' || !facts.sharedSpelling);
  const wholes = isTip(cell) ? steps.map((_, depth) => depth).filter((depth) => !tableOf(book, place.table)?.bySharedSpelling || depth > 1) : [];
  return h('div.tools', null,
    h('div.tool-row', null,
      h('button.quiet', { onclick: toggle('picking') }, 'Use another tip'),
      isTip(cell) && h('button.quiet', { onclick: () => change(removeTip(book, placesToChange()), 'Tip taken out') }, 'Leave with no tip'),
      axes.length > 0 && h('button.quiet', { 'aria-expanded': String(!!choices.splitting), onclick: toggle('splitting') }, 'Split'),
      wholes.map((depth) => h('button.quiet', {
        onclick: () => change(join(book, splitToJoin(depth), cell), 'Now one tip'),
      }, 'Use this tip for ', depth === 0 ? 'every word here' : ['all ', kindName(steps.slice(0, depth)), ' words']))),
    choices.splitting && h('div.tool-row.split-by', null, h('span', null, 'Split by'), axes.map((axis) => h('button.quiet', {
      onclick: () => change(split(book, placesToChange(), axis, hasWords), `Split by ${AXES[axis]}`),
    }, AXES[axis]))),
    drawMirrorChoice());
}

/** Used by: main.js, on every change. */
export function drawPanel() {
  const { place, choices } = store, cell = currentCell(), table = tableOf(store.book, place.table);
  const square = squareAt(store.book, place);
  const opposite = place.table ? null : mirrorOf(store.book, { ...place, path: [] });
  return [
    h('header.mistake', null, h('h1', null, table ? table.when : mistake(place, store.headWords)),
      opposite && h('button.quiet', { title: 'Open the opposite mistake', 'aria-label': 'Open the opposite mistake', onclick: () => go({ ...opposite, path: place.path }) }, '⇄')),
    drawInside(square),
    isUnreached(cell) || isSplit(cell) ? null : h('div.work', null, drawWords(), h('div.tip-side', null, choices.picking
      ? drawPicker((tip) => change(useTip(store.book, placesToChange(), tip.id), 'Tip put here'), toggle('picking'))
      : [drawFields(), drawFoot(), drawTools()])),
  ].filter(Boolean);
}
