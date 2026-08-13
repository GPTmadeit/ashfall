#!/usr/bin/env bash
# Ashfall test gate. Must pass before any phase is called done.
#
#   ./scripts/test.sh
#
# Runs headless and exits non-zero on the first failing suite.
#
# Phase 1 runs tests/MovementCheck.tscn, an interim harness that drives the player through the
# movement table and asserts the tuned values. Phase 2 replaces it with GUT; keep the invocation
# contract (headless, exit code) identical so this script stays a one-line change.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# Same discovery as lint.sh: neither Godot nor gdtoolkit is on PATH under Git Bash.
find_godot() {
  [ -n "${GODOT:-}" ] && { printf '%s' "$GODOT"; return; }
  command -v godot >/dev/null 2>&1 && { printf 'godot'; return; }
  local c
  for c in \
    "$LOCALAPPDATA/Microsoft/WinGet/Packages"/GodotEngine.GodotEngine_*/Godot_v*_win64.exe \
    "$LOCALAPPDATA/Microsoft/WinGet/Links/godot.exe" \
    "/c/Program Files/Godot"/Godot_v*.exe
  do
    case "$c" in *console*) continue ;; esac
    [ -x "$c" ] && { printf '%s' "$c"; return; }
  done
  printf 'godot'
}
GODOT="$(find_godot)"

RED=$'\033[31m'; GRN=$'\033[32m'; YEL=$'\033[33m'; OFF=$'\033[0m'

if ! command -v "$GODOT" >/dev/null 2>&1 && [ ! -x "$GODOT" ]; then
  printf '%s[SKIP]%s godot binary not found — set GODOT=/path/to/Godot_v4.5-stable_*\n' "$YEL" "$OFF"
  exit 1
fi

FAILED=0

run_suite() {
  local scene="$1"
  printf '\n%s==> %s%s\n' "$YEL" "$scene" "$OFF"
  if [ ! -f "${scene#res://}" ]; then
    printf '%s[SKIP]%s %s does not exist yet\n' "$YEL" "$OFF" "$scene"
    return
  fi
  "$GODOT" --headless --path . "$scene" 2>&1 | tr -d '\r'
  local status="${PIPESTATUS[0]}"
  if [ "$status" -ne 0 ]; then
    printf '%s[FAIL]%s %s exited %d\n' "$RED" "$OFF" "$scene" "$status"
    FAILED=1
  else
    printf '%s[ OK ]%s %s\n' "$GRN" "$OFF" "$scene"
  fi
}

run_suite "res://tests/MovementCheck.tscn"

printf '\n'
if [ "$FAILED" -ne 0 ]; then
  printf '%stest gate FAILED%s\n' "$RED" "$OFF"
  exit 1
fi
printf '%stest gate passed%s\n' "$GRN" "$OFF"
