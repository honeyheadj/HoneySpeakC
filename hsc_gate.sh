#!/usr/bin/env bash
# HoneySpeakC Law L1 Verification Gate (`hsc_gate.sh`)
# Pure Bash + stock Honey V1 (`~/bin/hny`) — ZERO Rust/C/Python/JS.
# Usage: ./hsc_gate.sh <file.hny> [--libs N] [--extra LIB]... [--pure-lib] [--orders 12] [--assert-pass]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
TARGET="${1:?Usage: hsc_gate.sh <file.hny> [--libs N] [--extra LIB]... [--pure-lib] [--orders 12] [--assert-pass]}"
shift

LIBS_N=11
PURE_LIB=0
ORDERS=12
ASSERT_PASS=0
EXTRA_LIBS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --libs)        LIBS_N="$2"; shift 2 ;;
    --standalone)  LIBS_N=0; shift ;;
    --extra)       EXTRA_LIBS+=("$2"); shift 2 ;;
    --pure-lib)    PURE_LIB=1; shift ;;
    --orders)      ORDERS="$2"; shift 2 ;;
    --assert-pass) ASSERT_PASS=1; shift ;;
    *) echo "Unknown flag: $1" >&2; exit 2 ;;
  esac
done

[[ -f "$TARGET" ]] || { echo "REFUSED: missing file $TARGET" >&2; exit 1; }

MAP_LIBS=()
while IFS= read -r ln; do
  ln="${ln%$'\r'}"
  [[ -z "$ln" || "$ln" == \#* ]] && continue
  MAP_LIBS+=("$ROOT/$ln")
done < "$ROOT/libs.list"

TMPD="$(mktemp -d "/tmp/hsc_gate_${$}_XXXXXX")"
trap 'rm -rf "${TMPD:-}"' EXIT

BUNDLE="$TMPD/bundle.hny"
: > "$BUNDLE"
cnt=0
for (( i=0; i<LIBS_N && i<${#MAP_LIBS[@]}; i++ )); do
  [[ -f "${MAP_LIBS[$i]}" ]] || continue
  cat "${MAP_LIBS[$i]}" >> "$BUNDLE"
  printf '\n' >> "$BUNDLE"
  cnt=$((cnt + 1))
done
for ex in "${EXTRA_LIBS[@]}"; do
  cat "$ex" >> "$BUNDLE"
  printf '\n' >> "$BUNDLE"
  cnt=$((cnt + 1))
done
cat "$TARGET" >> "$BUNDLE"
printf '\n' >> "$BUNDLE"
if (( PURE_LIB == 1 )); then
  printf 'ask 1\n' >> "$BUNDLE"
fi

if ! "$HNY" check "$BUNDLE" >/dev/null 2>"$TMPD/chk.err"; then
  echo "REFUSED: hny check failed on $(basename "$TARGET")" >&2
  cat "$TMPD/chk.err" >&2
  exit 1
fi

if ! "$HNY" run "$BUNDLE" --values >"$TMPD/val.out" 2>"$TMPD/val.err"; then
  echo "REFUSED: hny run failed on $(basename "$TARGET")" >&2
  cat "$TMPD/val.err" >&2
  exit 1
fi

if grep -qiE 'a wall|a choice|refused|error' "$TMPD/val.out" "$TMPD/val.err"; then
  echo "REFUSED: wall/choice detected in $(basename "$TARGET")" >&2
  cat "$TMPD/val.out" "$TMPD/val.err" >&2
  exit 1
fi

ASKS=$(wc -l < "$TMPD/val.out")
if (( ASSERT_PASS == 1 )); then
  if grep -qE ',[[:space:]]*0\]$|^0$' "$TMPD/val.out"; then
    echo "REFUSED: --assert-pass failed (zero verdict) in $(basename "$TARGET")" >&2
    cat "$TMPD/val.out" >&2
    exit 1
  fi
fi

if (( ORDERS > 1 )); then
  if ! "$HNY" run "$BUNDLE" --orders "$ORDERS" >"$TMPD/ord.out" 2>"$TMPD/ord.err"; then
    echo "REFUSED: --orders $ORDERS failed on $(basename "$TARGET")" >&2
    cat "$TMPD/ord.out" "$TMPD/ord.err" >&2
    exit 1
  fi
  if grep -qiE 'a wall|a choice|refused|differ|changed' "$TMPD/ord.out" "$TMPD/ord.err"; then
    echo "REFUSED: order dependence or wall detected (--orders $ORDERS) in $(basename "$TARGET")" >&2
    cat "$TMPD/ord.out" "$TMPD/ord.err" >&2
    exit 1
  fi
fi

echo "ADMITTED: $(basename "$TARGET") (libs=$cnt, asks=$ASKS, orders=$ORDERS, walls=0, choices=0)"
