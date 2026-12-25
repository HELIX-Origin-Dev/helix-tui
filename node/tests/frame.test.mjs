import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

import { renderThreePane } from '../src/frame.mjs';
import { S, visible } from '../src/theme.mjs';

const sampleModel = (over = {}) => ({
  titleLeft: 'HTU 0.1.0 — demo',
  titleRight: 'ready',
  actionsTitle: 'ACTIONS',
  actions: [
    { key: '1', label: 'Fetch', description: 'Download images' },
    { key: '2', label: 'Start', description: 'Boot instance' },
    { key: '3', label: 'Status', description: 'Show state' },
    { key: '4', label: 'Stop', description: 'Stop instance' },
    { key: '5', label: 'Doctor', description: 'Inspect host' },
  ],
  cursor: 0,
  detailsTitle: 'DETAILS & STATUS',
  detailRows: [
    { label: 'State', value: 'running', style: S.ok },
    { label: 'Lines', value: '2', style: S.muted },
  ],
  consoleTitle: 'CONSOLE',
  consoleEmpty: '(empty)',
  outputLines: ['line one', 'line two'],
  outputScroll: 0,
  hintText: '[Up/Dn] Move  [Q] Quit',
  ...over,
});

describe('renderThreePane', () => {
  for (const [w, h] of [
    [80, 24],
    [100, 30],
    [60, 18],
    [60, 12],
  ]) {
    it(`renders exact ${w}x${h} visible geometry`, () => {
      const lines = renderThreePane(sampleModel(), w, h).split('\n');
      assert.equal(lines.length, h);
      for (const line of lines) {
        assert.equal(visible(line).length, w);
      }
    });
  }

  it('supports ascii glyph mode and prompt/flash precedence', () => {
    const ascii = visible(
      renderThreePane(sampleModel({ flashText: 'BUSY', promptText: 'Prompt' }), 80, 24, {
        glyphMode: 'ascii',
      })
    );
    assert.ok(ascii.includes('+--'));
    assert.match(ascii, /BUSY/);
    assert.doesNotMatch(ascii, /Prompt/);

    const prompt = visible(renderThreePane(sampleModel({ promptText: 'Cmd > x' }), 80, 24));
    assert.match(prompt, /Cmd > x/);
  });

  it('paginates action lists and reserves right border padding', () => {
    const p1 = visible(renderThreePane(sampleModel({ cursor: 0 }), 60, 18));
    assert.match(p1, /ACTIONS 1\/2/);
    const p2 = visible(renderThreePane(sampleModel({ cursor: 4 }), 60, 18));
    assert.match(p2, /ACTIONS 2\/2/);
    assert.match(p2, /Doctor/);

    const long = visible(renderThreePane(sampleModel({ outputLines: ['x'.repeat(200)] }), 80, 24));
    for (const line of long.split('\n')) {
      if (line.includes('xxx')) assert.ok(line.endsWith('│ '));
    }
  });
});
