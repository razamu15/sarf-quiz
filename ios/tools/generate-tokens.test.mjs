// Tests for generate-tokens.mjs and css-values.mjs: the committed token files
// are what the generator writes from tokens.json, and the shadow reader reads
// only what it understands.
//
//   node ios/tools/generate-tokens.test.mjs
//
// Used by: agent-app-test.sh, before the app tests; and by hand after a change
// to the generator.

import assert from 'node:assert/strict';
import { test } from 'node:test';
import { shadowLayers } from './css-values.mjs';
import { generateTokenFiles, staleTokenFiles } from './generate-tokens.mjs';

test('every committed token file is what the generator writes', () => {
  assert.deepEqual(staleTokenFiles(generateTokenFiles().files), []);
});

test('a layer with no spread has spread 0', () => {
  assert.deepEqual(shadowLayers('0 1px 2px #1d1a160f'), [
    { x: 0, y: 1, blur: 2, spread: 0, color: { red: '0x1D', green: '0x1A', blue: '0x16', alpha: '0.059' } },
  ]);
});

test('layers keep their CSS order, and an offset can be negative', () => {
  assert.deepEqual(shadowLayers('0 -1px 0 #e0d8ca, 0 -10px 30px #1d1a1614'), [
    { x: 0, y: -1, blur: 0, spread: 0, color: { red: '0xE0', green: '0xD8', blue: '0xCA', alpha: '1.000' } },
    { x: 0, y: -10, blur: 30, spread: 0, color: { red: '0x1D', green: '0x1A', blue: '0x16', alpha: '0.078' } },
  ]);
});

test('a spread is read when it is written', () => {
  assert.deepEqual(shadowLayers('0 0 0 4px #1d1a16').map((layer) => layer.spread), [4]);
});

// Each of these would need a guess to draw, so the parser stops instead.
test('a layer it cannot read is refused, not guessed', () => {
  const refused = [
    'inset 0 1px 2px #1d1a16',
    '0 1px 2px rgba(29, 26, 22, 0.06)',
    '0 0.5px 1px #1d1a16',
    '0 1px 2px black',
    '0 1px #1d1a16',
    '0 1px 2px 3px 4px #1d1a16',
    '0 1em 2px #1d1a16',
    '0 1px -2px #1d1a16',
    '',
  ];
  for (const css of refused) {
    assert.throws(() => shadowLayers(css), /can't read the shadow layer/, `accepted "${css}"`);
  }
});
