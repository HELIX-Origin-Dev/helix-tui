#!/usr/bin/env node
/**
 * Minimal runnable demo for @helix-origin-dev/helix-tui (Node.js ESM).
 */
import {
  S,
  appendOutput,
  createTuiState,
  moveCursor,
  renderThreePane,
  runThreePaneApp,
  scrollOutput,
} from '../src/index.mjs';

const ITEMS = [
  { key: '1', label: 'Alpha task', description: 'Log a message from the Alpha action.' },
  { key: '2', label: 'Beta check', description: 'Log a status check from Beta.' },
  { key: '3', label: 'Gamma info', description: 'Show a summary line in the console pane.' },
];

let state = appendOutput(createTuiState(), ['HELIX TUI Node.js demo ready.']);

runThreePaneApp({
  tickMs: 0,
  render: (width, height) =>
    renderThreePane(
      {
        titleLeft: 'HELIX TUI Demo',
        titleRight: 'node · ready',
        actionsTitle: 'ACTIONS',
        actions: ITEMS,
        cursor: state.cursor,
        detailsTitle: 'DETAILS & STATUS',
        detailRows: [
          { label: 'Selected', value: ITEMS[state.cursor].label, style: S.accent },
          { label: 'Lines', value: String(state.output.lines.length), style: S.muted },
        ],
        consoleTitle: 'CONSOLE',
        consoleEmpty: '(no output yet)',
        outputLines: state.output.lines,
        outputScroll: state.output.scroll,
        hintText: '[Up/Dn] Move  [Enter] Run  [PgUp/PgDn] Scroll  [Q/Esc] Quit',
      },
      width,
      height
    ),
  onKey: (ev, ctrl) => {
    if (ev.type === 'ctrl-c' || ev.type === 'escape' || (ev.type === 'char' && ev.value.toLowerCase() === 'q')) {
      ctrl.exit(0);
      return;
    }
    if (ev.type === 'up') state = moveCursor(state, -1, ITEMS.length);
    else if (ev.type === 'down') state = moveCursor(state, 1, ITEMS.length);
    else if (ev.type === 'pageup') state = scrollOutput(state, 5);
    else if (ev.type === 'pagedown') state = scrollOutput(state, -5);
    else if (ev.type === 'enter') {
      state = appendOutput(state, [`Ran: ${ITEMS[state.cursor].label}`]);
    }
  },
});
