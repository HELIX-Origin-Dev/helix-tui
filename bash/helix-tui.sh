#!/usr/bin/env bash
# helix-tui.sh — reusable POSIX Bash 4+ library for HELIX three-pane TUIs.
# Source this file from shell scripts:  . /path/to/bash/helix-tui.sh

if [ -n "${_HELIX_TUI_SH_LOADED:-}" ]; then
  return 0 2>/dev/null || exit 0
fi
_HELIX_TUI_SH_LOADED=1

TUI_RESET=$'\033[0m'
TUI_BOLD=$'\033[1m'
TUI_DIM=$'\033[2m'
TUI_INVERSE=$'\033[7m'
TUI_ACCENT=$'\033[96m'
TUI_ACCENT2=$'\033[94m'
TUI_TEXT=$'\033[97m'
TUI_MUTED=$'\033[90m'
TUI_OK=$'\033[92m'
TUI_WARN=$'\033[93m'
TUI_ERR=$'\033[91m'

tui_init_glyphs() {
  local mode="${1:-unicode}"
  if [ "$mode" = "ascii" ]; then
    TUI_H='-'
    TUI_V='|'
    TUI_TL='+'
    TUI_TR='+'
    TUI_BL='+'
    TUI_BR='+'
    TUI_PTR='>'
    TUI_ELLIPSIS='.'
  else
    TUI_H='─'
    TUI_V='│'
    TUI_TL='╭'
    TUI_TR='╮'
    TUI_BL='╰'
    TUI_BR='╯'
    TUI_PTR='❯'
    TUI_ELLIPSIS='…'
  fi
}

tui_init_glyphs unicode

tui_enter_alt() {
  printf '\033[?1049h\033[?25l'
}

tui_leave_alt() {
  printf '\033[?25h\033[?1049l%s' "$TUI_RESET"
}

_tui_repeat() {
  local ch="$1"
  local count="$2"
  local out=""
  local i=0
  while [ "$i" -lt "$count" ]; do
    out="${out}${ch}"
    i=$((i + 1))
  done
  printf '%s' "$out"
}

# Fit plain text to exactly <width> characters (truncate with ellipsis or pad).
tui_fit() {
  local text="$1"
  local width="$2"
  if [ "$width" -le 0 ]; then
    return 0
  fi
  local len="${#text}"
  if [ "$len" -gt "$width" ]; then
    if [ "$width" -eq 1 ]; then
      printf '%s' "$TUI_ELLIPSIS"
    else
      printf '%s%s' "${text:0:$((width - 1))}" "$TUI_ELLIPSIS"
    fi
  else
    local pad=$((width - len))
    printf '%s%s' "$text" "$(_tui_repeat ' ' "$pad")"
  fi
}

tui_box_top() {
  local title="$1"
  local width="$2"
  local color="${3:-$TUI_ACCENT}"
  if [ -z "$title" ]; then
    printf '%s%s%s%s%s\n' "$color" "$TUI_TL" "$(_tui_repeat "$TUI_H" $((width - 2)))" "$TUI_TR" "$TUI_RESET"
    return 0
  fi
  local prefix="${TUI_TL}${TUI_H} ${title} "
  local rem=$((width - ${#prefix} - 1))
  if [ "$rem" -lt 0 ]; then
    local inner_w=$((width - 3))
    local cut="${title:0:$inner_w}"
    printf '%s%s%s%s%s\n' "$color" "${TUI_TL}${TUI_H}" "$cut" "$TUI_TR" "$TUI_RESET"
    return 0
  fi
  printf '%s%s%s%s%s\n' "$color" "$prefix" "$(_tui_repeat "$TUI_H" "$rem")" "$TUI_TR" "$TUI_RESET"
}

tui_box_bottom() {
  local width="$1"
  local color="${2:-$TUI_ACCENT}"
  printf '%s%s%s%s%s\n' "$color" "$TUI_BL" "$(_tui_repeat "$TUI_H" $((width - 2)))" "$TUI_BR" "$TUI_RESET"
}

tui_box_row() {
  local text="$1"
  local width="$2"
  local border_color="${3:-$TUI_ACCENT}"
  local text_color="${4:-$TUI_TEXT}"
  local inner=$((width - 4))
  if [ "$inner" -lt 0 ]; then inner=0; fi
  local fitted
  fitted="$(tui_fit "$text" "$inner")"
  printf '%s%s%s %s%s %s%s%s\n' \
    "$border_color" "$TUI_V" "$TUI_RESET" \
    "$text_color" "$fitted" \
    "$border_color" "$TUI_V" "$TUI_RESET"
}

tui_title_bar() {
  local left="$1"
  local right="$2"
  local width="$3"
  local inner=$((width - 4))
  if [ "$inner" -lt 1 ]; then inner=1; fi
  local right_len="${#right}"
  local left_w=$((inner - right_len))
  if [ "$right_len" -gt 0 ]; then
    left_w=$((left_w - 1))
  fi
  if [ "$left_w" -lt 1 ]; then left_w=1; fi
  local fitted_left
  fitted_left="$(tui_fit "$left" "$left_w")"
  local content="$fitted_left"
  if [ "$right_len" -gt 0 ]; then
    content="${fitted_left} ${right}"
  fi
  local full
  full="$(tui_fit "$content" "$inner")"
  tui_box_top "" "$width" "$TUI_ACCENT"
  printf '%s%s%s %s%s %s%s%s\n' \
    "$TUI_ACCENT" "$TUI_V" "$TUI_RESET" \
    "$TUI_ACCENT" "$full" \
    "$TUI_ACCENT" "$TUI_V" "$TUI_RESET"
  tui_box_bottom "$width" "$TUI_ACCENT"
}

tui_hint_bar() {
  local text="$1"
  local width="$2"
  tui_box_top "" "$width" "$TUI_ACCENT"
  tui_box_row "$text" "$width" "$TUI_ACCENT" "$TUI_MUTED"
  tui_box_bottom "$width" "$TUI_ACCENT"
}

tui_kv_row() {
  local label="$1"
  local value="$2"
  local width="$3"
  local label_w="${4:-8}"
  local padded_label
  padded_label="$(tui_fit "$label" "$label_w")"
  tui_box_row "${padded_label} : ${value}" "$width" "$TUI_MUTED" "$TUI_TEXT"
}

# Read a single keypress and print a semantic event name to stdout.
tui_read_key() {
  local key=""
  IFS= read -rsn1 key || return 1
  if [ "$key" = $'\033' ]; then
    local seq=""
    IFS= read -rsn2 -t 0.05 seq || true
    case "$seq" in
      '[A'|'OA') printf 'up\n' ;;
      '[B'|'OB') printf 'down\n' ;;
      '[C'|'OC') printf 'right\n' ;;
      '[D'|'OD') printf 'left\n' ;;
      '[H') printf 'home\n' ;;
      '[F') printf 'end\n' ;;
      *) printf 'escape\n' ;;
    esac
    return 0
  fi
  case "$key" in
    ''|$'\n'|$'\r') printf 'enter\n' ;;
    $'\t') printf 'tab\n' ;;
    $'\177'|$'\b') printf 'backspace\n' ;;
    $'\003'|$'\004') printf 'ctrl-c\n' ;;
    *) printf 'char:%s\n' "$key" ;;
  esac
}
