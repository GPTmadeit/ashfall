#!/usr/bin/env bash
# Ashfall lint gate. Must pass before any phase is called done.
#
#   ./scripts/lint.sh          format check + lint + engine parse check
#   ./scripts/lint.sh --fix    rewrite files with gdformat, then lint + parse check
#
# Requires: gdtoolkit 4 (pip install "gdtoolkit==4.*") and the Godot 4.5 binary.
# On Windows, run this from Git Bash. Set GODOT to your binary if it is not on PATH:
#   GODOT="/c/Program Files/Godot/Godot_v4.5-stable_win64.exe" ./scripts/lint.sh

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

GODOT="${GODOT:-godot}"
FIX=0
[ "${1:-}" = "--fix" ] && FIX=1

RED=$'\033[31m'; GRN=$'\033[32m'; YEL=$'\033[33m'; OFF=$'\033[0m'
FAILED=0

step() { printf '\n%s==> %s%s\n' "$YEL" "$1" "$OFF"; }
fail() { printf '%s[FAIL]%s %s\n' "$RED" "$OFF" "$1"; FAILED=1; }
ok()   { printf '%s[ OK ]%s %s\n' "$GRN" "$OFF" "$1"; }
skip() { printf '%s[SKIP]%s %s\n' "$YEL" "$OFF" "$1"; }

# Collect project scripts. Excludes engine cache and the Android build template.
mapfile -t GD_FILES < <(
  find . -name '*.gd' \
    -not -path './.godot/*' \
    -not -path './android/build/*' \
    -not -path './addons/*' \
    | sort
)

if [ "${#GD_FILES[@]}" -eq 0 ]; then
  skip "no .gd files yet"
else
  printf 'linting %d script(s)\n' "${#GD_FILES[@]}"
fi

# ---------------------------------------------------------------- gdformat
step "gdformat"
if ! command -v gdformat >/dev/null 2>&1; then
  skip "gdformat not found — pip install \"gdtoolkit==4.*\""
elif [ "${#GD_FILES[@]}" -eq 0 ]; then
  skip "nothing to format"
elif [ "$FIX" -eq 1 ]; then
  gdformat "${GD_FILES[@]}" && ok "reformatted" || fail "gdformat errored"
else
  gdformat --check "${GD_FILES[@]}" && ok "formatting clean" \
    || fail "formatting drift — run ./scripts/lint.sh --fix"
fi

# ------------------------------------------------------------------ gdlint
step "gdlint"
if ! command -v gdlint >/dev/null 2>&1; then
  skip "gdlint not found — pip install \"gdtoolkit==4.*\""
elif [ "${#GD_FILES[@]}" -eq 0 ]; then
  skip "nothing to lint"
else
  gdlint "${GD_FILES[@]}" && ok "lint clean" || fail "gdlint reported problems"
fi

# ------------------------------------------------- godot parse / type check
# --check-only parses and type-checks a single script without running it. Looping is slower
# than one editor import pass but attributes errors to a specific file, which is what we want
# out of a gate.
step "godot --check-only"
if ! command -v "$GODOT" >/dev/null 2>&1 && [ ! -x "$GODOT" ]; then
  skip "godot binary not found — set GODOT=/path/to/Godot_v4.5-stable_*"
elif [ "${#GD_FILES[@]}" -eq 0 ]; then
  skip "nothing to check"
else
  PARSE_FAILED=0
  for f in "${GD_FILES[@]}"; do
    if ! out="$("$GODOT" --headless --path . --check-only --script "$f" 2>&1)"; then
      printf '%s\n' "$out"
      PARSE_FAILED=1
    elif printf '%s' "$out" | grep -qiE 'SCRIPT ERROR|Parse Error|ERROR:'; then
      printf '%s\n%s\n' "$f" "$out"
      PARSE_FAILED=1
    fi
  done
  [ "$PARSE_FAILED" -eq 0 ] && ok "all scripts parse and type-check" \
    || fail "engine reported script errors"
fi

# ------------------------------------------------------------------ verdict
printf '\n'
if [ "$FAILED" -ne 0 ]; then
  printf '%slint gate FAILED%s\n' "$RED" "$OFF"
  exit 1
fi
printf '%slint gate passed%s\n' "$GRN" "$OFF"
