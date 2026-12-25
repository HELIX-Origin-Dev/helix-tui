#!/usr/bin/env bash
# Non-interactive smoke test for bash/helix-tui.sh (unicode & ascii widths).
set -euo pipefail

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
LIB="$SCRIPT_DIR/../bash/helix-tui.sh"

bash -n "$LIB"

# shellcheck source=../bash/helix-tui.sh
. "$LIB"

strip_ansi() {
  sed -E $'s/\x1b\\[[0-9;]*m//g'
}

check_mode() {
  local mode="$1"
  local width=60
  tui_init_glyphs "$mode"
  local frame
  frame="$(
    tui_title_bar "HTU 0.1.0 — bash" "ready" "$width"
    tui_box_top "ACTIONS" "$width" "$TUI_ACCENT"
    tui_box_row "${TUI_PTR} [1] Example action" "$width" "$TUI_ACCENT" "$TUI_TEXT"
    tui_kv_row "State" "running" "$width" 8
    tui_box_bottom "$width" "$TUI_ACCENT"
    tui_hint_bar "[Up/Dn] Move  [Enter] Run  [Q] Quit" "$width"
  )"
  local line_num=0
  while IFS= read -r line; do
    line_num=$((line_num + 1))
    local plain
    plain="$(printf '%s' "$line" | strip_ansi)"
    # Count characters (locale-safe UTF-8 char length via LC_ALL=C.UTF-8 fallback).
    local len
    len="$(LC_ALL="${LC_ALL:-C.UTF-8}" bash -c 's="$1"; printf "%s" "${#s}"' _ "$plain")"
    if [ "$len" -ne "$width" ]; then
      printf 'FAIL [%s] line %d expected width %d, got %d: %s\n' "$mode" "$line_num" "$width" "$len" "$plain" >&2
      exit 1
    fi
  done <<< "$frame"
  printf 'PASS [%s]: %d lines all exactly %d columns wide\n' "$mode" "$line_num" "$width"
}

check_mode unicode
check_mode ascii
