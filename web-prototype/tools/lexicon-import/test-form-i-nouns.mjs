// node tools/lexicon-import/test-form-i-nouns.mjs

import assert from 'node:assert/strict';
import { checkPlaceNoun, checkToolNouns } from './check-form-i-nouns.mjs';

const tool = (word, meaning = 'a tool') => [{ word, meaning }];
for (const [rootKey, word] of [['فتح', 'مِفْتَاح'], ['كنس', 'مِكْنَسَة'], ['قصص', 'مِقَصّ'], ['رقق', 'مِرْقَاق'], ['وزن', 'مِيزَان'],
  ['صفو', 'مِصْفَاة'], ['دحو', 'مِدْحَى'], ['ءزر', 'مِئْزَر'], ['طفء', 'مِطْفَأَة'], ['قيس', 'مِقْيَاس']]) {
  assert.doesNotThrow(() => checkToolNouns(rootKey, tool(word)), word);
}
for (const [rootKey, word] of [['سجد', 'مَسْجِد'], ['طير', 'مَطَار'], ['فرر', 'مَفَرّ']]) {
  assert.equal(checkPlaceNoun(rootKey, word), word);
}
assert.throws(() => checkToolNouns('فتح', tool('مَفْتَح')), /does not open/);       // a place noun in the tools' file
assert.throws(() => checkToolNouns('فتح', tool('مِكْنَسَة')), /not its letters/);   // another root's noun
assert.throws(() => checkToolNouns('فتح', tool('مِفْتَاح', ' ')), /no meaning/);
assert.throws(() => checkToolNouns('فتح', []), /leave the verb out/);
assert.throws(() => checkPlaceNoun('سجد', 'مِسْجَد'), /does not open/);
console.log('form I nouns: all pass');
