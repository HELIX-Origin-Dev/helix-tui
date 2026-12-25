import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

import {
  GLYPHS,
  S,
  fit,
  paint,
  resolveGlyphs,
  row,
  rowPadded,
  visible,
  wrapText,
} from '../src/theme.mjs';

describe('theme helpers', () => {
  it('resolves rounded, square, and ascii glyph sets', () => {
    assert.equal(resolveGlyphs('rounded').tl, '╭');
    assert.equal(resolveGlyphs('square').tl, '┌');
    assert.equal(resolveGlyphs('ascii').tl, '+');
    assert.equal(resolveGlyphs('unknown'), GLYPHS.rounded);
  });

  it('strips ANSI escapes with visible()', () => {
    assert.equal(visible(paint(S.accent, 'hello')), 'hello');
  });

  it('pads, truncates, and reserves right padding column', () => {
    assert.equal(visible(row([{ t: 'abc' }], 8)), 'abc     ');
    assert.equal(visible(row([{ t: 'abcdefgh' }], 5)), 'abcd…');
    assert.equal(visible(row([{ t: 'abcdefgh' }], 5, undefined, GLYPHS.ascii)), 'abcd.');
    assert.equal(visible(rowPadded([{ t: 'abcdefgh' }], 5)), 'abc… ');
    assert.equal(visible(fit('hello world', 8)), 'hello w…');
  });

  it('wraps words to column width', () => {
    assert.deepEqual(wrapText('one two three four', 9), ['one two', 'three', 'four']);
  });
});
