import { describe, it } from 'node:test';
import assert from 'node:assert/strict';

import { decodeKeys } from '../src/keys.mjs';

describe('decodeKeys', () => {
  it('decodes CSI and SS3 arrow keys', () => {
    const csi = decodeKeys('\x1b[A\x1b[B\x1b[C\x1b[D');
    assert.deepEqual(csi.events.map((e) => e.type), ['up', 'down', 'right', 'left']);
    const ss3 = decodeKeys('\x1bOA\x1bOB\x1bOC\x1bOD');
    assert.deepEqual(ss3.events.map((e) => e.type), ['up', 'down', 'right', 'left']);
  });

  it('decodes paging, home/end, delete, and simple keys', () => {
    const nav = decodeKeys('\x1b[5~\x1b[6~\x1b[H\x1b[F\x1b[1~\x1b[4~\x1b[3~');
    assert.deepEqual(
      nav.events.map((e) => e.type),
      ['pageup', 'pagedown', 'home', 'end', 'home', 'end', 'delete']
    );
    const simple = decodeKeys('\r\n\t\x7f\x03\x04a');
    assert.deepEqual(
      simple.events.map((e) => e.type),
      ['enter', 'enter', 'tab', 'backspace', 'ctrl-c', 'ctrl-c', 'char']
    );
  });

  it('holds split escape sequences and resolves dangling Escape when final', () => {
    const part = decodeKeys('\x1b[');
    assert.deepEqual(part.events, []);
    assert.equal(part.rest, '\x1b[');
    assert.deepEqual(decodeKeys(part.rest + 'A').events.map((e) => e.type), ['up']);

    const esc = decodeKeys('\x1b');
    assert.equal(esc.rest, '\x1b');
    assert.deepEqual(decodeKeys(esc.rest, true).events.map((e) => e.type), ['escape']);
  });
});
