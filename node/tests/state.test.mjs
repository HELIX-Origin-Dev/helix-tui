import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

import {
  OUTPUT_CAP,
  appendOutput,
  createTuiState,
  moveCursor,
  pageCount,
  pageOf,
  promptEdit,
  scrollOutput,
  setCursor,
  setPrompt,
} from '../src/state.mjs';

describe('state helpers', () => {
  it('wraps and clamps cursors and computes pages', () => {
    const st = createTuiState();
    assert.equal(moveCursor(st, -1, 5).cursor, 4);
    assert.equal(setCursor(st, 99, 5).cursor, 4);
    assert.equal(pageCount(11, 4), 3);
    assert.equal(pageOf(9, 11, 4), 2);
    assert.equal(pageCount(11, 0), 1);
  });

  it('caps output and preserves scroll offset when scrolled up', () => {
    const many = Array.from({ length: OUTPUT_CAP + 20 }, (_, i) => `l${i}`);
    const capped = appendOutput(createTuiState(), many);
    assert.equal(capped.output.lines.length, OUTPUT_CAP);
    assert.equal(capped.output.lines[0], 'l20');

    let scrolled = appendOutput(createTuiState(), ['a', 'b', 'c']);
    scrolled = scrollOutput(scrolled, 2);
    scrolled = appendOutput(scrolled, ['d']);
    assert.equal(scrolled.output.scroll, 3);
  });

  it('edits, submits, and cancels prompts', () => {
    let st = setPrompt(createTuiState(), { label: 'Cmd' });
    st = promptEdit(st, { type: 'char', value: 'h' }).state;
    st = promptEdit(st, { type: 'char', value: 'i' }).state;
    const sub = promptEdit(st, { type: 'enter' });
    assert.equal(sub.submit, 'hi');
    assert.equal(sub.state.prompt, null);

    const cancel = promptEdit(setPrompt(createTuiState(), { label: 'X' }), { type: 'escape' });
    assert.equal(cancel.submit, null);
    assert.equal(cancel.state.prompt, null);
  });
});
