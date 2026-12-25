#!/usr/bin/env bash
# HoneySpeakC (`मधुवाक्संकलकः`) v0.1.0 — Sovereign Self-Hosted Compiler CLI
# Pure Bash + POSIX awk + stock Honey V1 (`~/bin/hny`) ONLY.
# ZERO Rust, ZERO C, ZERO LLVM/Cranelift, ZERO Python, ZERO JavaScript.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
HSC_VER="v0.1.0"
HSC_TMPD=""

cleanup_tmp() {
  if [[ -n "${HSC_TMPD:-}" && -d "$HSC_TMPD" ]]; then
    rm -rf "$HSC_TMPD"
  fi
}
trap cleanup_tmp EXIT

make_tmpd() {
  local pfx="$1"
  HSC_TMPD="$(mktemp -d "/tmp/${pfx}_${$}_XXXXXX")"
  printf '%s' "$HSC_TMPD"
}

usage() {
  cat <<'EOF'
HoneySpeakC (`मधुवाक्संकलकः`) v0.1.0 — Pure HoneySpeak Self-Hosted Compiler CLI
Usage:
  honeyspeakc.sh version
  honeyspeakc.sh treeshake <bundle.hny> <entry_expr> -o <out.hny> [--verify]
  honeyspeakc.sh jump --kind <1..4> [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S] [-o out.hny]
  honeyspeakc.sh spirv [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S --kind K] [-o out.spv]
  honeyspeakc.sh elf-x86 [--m M --ticks T --c0 A --bias B --seed S] -o <out.elf>
  honeyspeakc.sh elf-avx2 [--c0 A --bias B --lanes l0,l1,l2,l3,l4,l5,l6,l7] -o <out.elf>
  honeyspeakc.sh elf-riscv [--w W --m M --c0 A --bias B --seed S] -o <out.elf>
  honeyspeakc.sh netlist [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S --kind K] [-o out.v] [--summary]
  honeyspeakc.sh dispatch "<sanskrit_term>" [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S --kind K]
  honeyspeakc.sh self-host
  honeyspeakc.sh graphify [out_graph.json]
EOF
}

die() {
  echo "honeyspeakc: error: $*" >&2
  exit 1
}

require_hny() {
  [[ -x "$HNY" ]] || die "Honey V1 binary not found or not executable: $HNY"
}

require_lib() {
  local p="$1"
  [[ -f "$p" ]] || die "missing compiler library: $p"
}

# Convert CLI integer (including negative `-N`) into Honey V1 expression (`(0 - N)`).
hny_num() {
  local v="$1"
  if [[ "$v" =~ ^-([0-9]+)$ ]]; then
    printf '(0 - %s)' "${BASH_REMATCH[1]}"
  elif [[ "$v" =~ ^[0-9]+$ ]]; then
    printf '%s' "$v"
  else
    die "expected integer value, got: $v"
  fi
}

# Core POSIX-awk lazy-BFS fixed-point tree-shaker over any `.hny` bundle.
# Works cleanly in both mawk and gawk; LC_ALL=C preserves raw UTF-8 verbatim.
run_treeshake_awk() {
  local bundle="$1"
  local entry_expr="$2"
  local out_file="$3"
  local stats_file="$4"

  LC_ALL=C awk -v ENTRY="$entry_expr" -v STATS="$stats_file" '
    function strip_sc(s,    out, q) {
      out = ""
      while (match(s, /"|--/)) {
        if (substr(s, RSTART, 2) == "--") {
          out = out substr(s, 1, RSTART - 1)
          s = ""
          break
        }
        out = out substr(s, 1, RSTART - 1) " "
        s = substr(s, RSTART + 1)
        q = index(s, "\"")
        if (q > 0) {
          s = substr(s, q + 1)
        } else {
          s = ""
          break
        }
      }
      return out s
    }

    function trim(s) {
      sub(/^[ \t]+/, "", s)
      sub(/[ \t]+$/, "", s)
      return s
    }

    {
      raw = $0
      sub(/\r$/, "", raw)

      # Blank line
      if (raw ~ /^[ \t]*$/) next

      # Comment line: preserve `-- choice <sym>:` and `-- no jump <sym>:` annotations
      if (raw ~ /^[ \t]*--/) {
        if (raw ~ /^[ \t]*--[ \t]*(choice|no jump)[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*:/) {
          c = raw
          sub(/^[ \t]*--[ \t]*(choice|no jump)[ \t]+/, "", c)
          sub(/[ \t]*:.*$/, "", c)
          if (c != "" && !(c in choice_cmt)) {
            choice_cmt[c] = raw
          }
        }
        next
      }

      # Preserve supply directives (e.g. supply "HE-JON-01")
      if (raw ~ /^[ \t]*supply[ \t]+/) {
        if (!(raw in sup_seen)) {
          sup_seen[raw] = 1
          supplies[++nsup] = raw
        }
        next
      }

      # Drop existing ask directives (replaced by new entry_expr)
      if (raw ~ /^[ \t]*ask[ \t]+/) next

      # Parse top-level definition: name = rhs  OR  name(p1, p2, ...) = rhs
      eq = index(raw, "=")
      if (eq <= 1) next
      if (substr(raw, eq + 1, 1) == "=") next

      lhs = trim(substr(raw, 1, eq - 1))
      if (lhs ~ /^[A-Za-z_][A-Za-z0-9_]*([ \t]*\([^)]*\))?$/) {
        name = lhs
        sub(/[ \t]*\(.*$/, "", name)
        if (!(name in def_raw)) {
          def_order[++ndef] = name
          def_raw[name] = raw
        }
      }
    }

    END {
      # Seed BFS worklist from identifiers in ENTRY (outside strings & comments)
      qhead = 0
      qtail = 0
      eclean = strip_sc(ENTRY)
      gsub(/[^A-Za-z0-9_]+/, " ", eclean)
      ne = split(eclean, etoks, " ")
      for (i = 1; i <= ne; i++) {
        tok = etoks[i]
        if (tok != "" && (tok in def_raw) && !(tok in seen)) {
          seen[tok] = 1
          q[++qtail] = tok
        }
      }

      # Lazy BFS transitive reachability closure
      while (qhead < qtail) {
        cur = q[++qhead]
        line = def_raw[cur]
        eq = index(line, "=")
        lhs = trim(substr(line, 1, eq - 1))
        rhs = substr(line, eq + 1)

        # Extract local parameter names so shadowed params do not pull unrelated globals
        delete local_p
        lp = index(lhs, "(")
        if (lp > 0) {
          pstr = substr(lhs, lp + 1)
          sub(/\)[ \t]*$/, "", pstr)
          gsub(/[^A-Za-z0-9_]+/, " ", pstr)
          np = split(pstr, plist, " ")
          for (j = 1; j <= np; j++) {
            if (plist[j] != "") local_p[plist[j]] = 1
          }
        }

        rclean = strip_sc(rhs)
        gsub(/[^A-Za-z0-9_]+/, " ", rclean)
        nr = split(rclean, rtoks, " ")
        for (j = 1; j <= nr; j++) {
          tok = rtoks[j]
          if (tok != "" && !(tok in local_p) && (tok in def_raw) && !(tok in seen)) {
            seen[tok] = 1
            q[++qtail] = tok
          }
        }
      }

      # Emit preserved supply directives
      for (i = 1; i <= nsup; i++) {
        print supplies[i]
      }

      # Emit reachable definitions in original deterministic order
      out_defs = 0
      for (i = 1; i <= ndef; i++) {
        name = def_order[i]
        if (name in seen) {
          if (name in choice_cmt) {
            print choice_cmt[name]
          }
          print def_raw[name]
          out_defs++
        }
      }

      print "ask " ENTRY

      printf "%d %d\n", ndef, out_defs > STATS
      close(STATS)
    }
  ' "$bundle" > "$out_file"
}

cmd_version() {
  require_hny
  printf 'HoneySpeakC %s (मधुवाक्संकलकः — 6 pure HoneySpeak layers, 0 Rust/C/Python)\n' "$HSC_VER"
  "$HNY" version
}

cmd_treeshake() {
  require_hny
  local bundle="" entry_expr="" out_file="" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_file="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      -*) die "treeshake: unknown option $1" ;;
      *)
        if [[ -z "$bundle" ]]; then
          bundle="$1"
        elif [[ -z "$entry_expr" ]]; then
          entry_expr="$1"
        else
          die "treeshake: unexpected positional arg: $1"
        fi
        shift
        ;;
    esac
  done

  [[ -n "$bundle" && -n "$entry_expr" && -n "$out_file" ]] || \
    die "usage: honeyspeakc.sh treeshake <bundle.hny> <entry_expr> -o <out.hny> [--verify]"
  [[ -f "$bundle" ]] || die "bundle file not found: $bundle"

  local tmpd
  tmpd="$(make_tmpd hsc_shake)"

  local stats_file="$tmpd/stats.txt"
  mkdir -p "$(dirname "$out_file")"
  run_treeshake_awk "$bundle" "$entry_expr" "$out_file" "$stats_file"

  local in_defs out_defs in_bytes out_bytes saved_pct
  read -r in_defs out_defs < "$stats_file"
  in_bytes="$(wc -c < "$bundle" | tr -d '[:space:]')"
  out_bytes="$(wc -c < "$out_file" | tr -d '[:space:]')"
  saved_pct="$(LC_ALL=C awk -v a="$in_bytes" -v b="$out_bytes" 'BEGIN{ if (a < 1) printf "0.00"; else printf "%.2f", (1.0 - (b / a)) * 100.0 }')"

  printf 'TREESHAKE_OK: in_bytes=%s out_bytes=%s in_defs=%s out_defs=%s saved_pct=%s%%\n' \
    "$in_bytes" "$out_bytes" "$in_defs" "$out_defs" "$saved_pct"

  if (( verify == 1 )); then
    local full_run="$tmpd/full_run.hny"
    # Strip any existing top-level ask lines so --verify works on both libraries and Stage-1 files
    LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$bundle" > "$full_run"
    printf '\nask %s\n' "$entry_expr" >> "$full_run"

    local t0 t1 t2 t3 full_ms shaken_ms speedup
    t0="$(date +%s%3N)"
    "$HNY" run "$full_run" --values > "$tmpd/full.out" 2>"$tmpd/full.err" || \
      { cat "$tmpd/full.err" >&2; die "full bundle evaluation failed"; }
    t1="$(date +%s%3N)"
    full_ms=$((t1 - t0))

    t2="$(date +%s%3N)"
    "$HNY" run "$out_file" --values > "$tmpd/shaken.out" 2>"$tmpd/shaken.err" || \
      { cat "$tmpd/shaken.err" >&2; die "shaken bundle evaluation failed"; }
    t3="$(date +%s%3N)"
    shaken_ms=$((t3 - t2))

    if grep -qiE 'a wall|a choice|refused|error' "$tmpd/full.out" "$tmpd/full.err" "$tmpd/shaken.out" "$tmpd/shaken.err"; then
      cat "$tmpd/full.out" "$tmpd/full.err" "$tmpd/shaken.out" "$tmpd/shaken.err" >&2
      die "TREESHAKE_VERIFY_FAIL: wall or choice detected"
    fi

    if ! cmp -s "$tmpd/full.out" "$tmpd/shaken.out"; then
      echo "TREESHAKE_VERIFY_FAIL: outputs differ!" >&2
      diff -u "$tmpd/full.out" "$tmpd/shaken.out" >&2 || true
      exit 1
    fi

    speedup="$(LC_ALL=C awk -v a="$full_ms" -v b="$shaken_ms" 'BEGIN{ if (b < 1) b = 1; printf "%.2f", a / b }')"
    printf 'TREESHAKE_VERIFY_OK: bit_exact=1 full_ms=%s shaken_ms=%s speedup=%sx\n' \
      "$full_ms" "$shaken_ms" "$speedup"
  fi
}

cmd_jump() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_jump_lower.hny"

  local kind=1 w=16 h=1 m=997 ticks=1000 c0=3 cr=5 cl=0 bias=7 seed=11 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --kind)  kind="$2"; shift 2 ;;
      --w)     w="$2"; shift 2 ;;
      --h)     h="$2"; shift 2 ;;
      --m)     m="$2"; shift 2 ;;
      --ticks) ticks="$2"; shift 2 ;;
      --c0)    c0="$2"; shift 2 ;;
      --cr)    cr="$2"; shift 2 ;;
      --cl)    cl="$2"; shift 2 ;;
      --bias)  bias="$2"; shift 2 ;;
      --seed)  seed="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "jump: unknown option $1" ;;
    esac
  done

  local tmpd
  tmpd="$(make_tmpd hsc_jump)"

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_jump_lower.hny" > "$tmpd/prog.hny"
  printf '\nhsc_cli_ir = hsi_ir_make(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)\nask bytes(hsj_emit_hny(hsc_cli_ir))\n' \
    "$(hny_num "$kind")" "$(hny_num "$w")" "$(hny_num "$h")" "$(hny_num "$m")" "$(hny_num "$ticks")" \
    "$(hny_num "$c0")" "$(hny_num "$cr")" "$(hny_num "$cl")" "$(hny_num "$bias")" "$(hny_num "$seed")" >> "$tmpd/prog.hny"

  if [[ -n "$out" ]]; then
    mkdir -p "$(dirname "$out")"
    "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  else
    "$HNY" run "$tmpd/prog.hny" --bytes
  fi
}

cmd_spirv() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"

  local kind=1 w=64 h=1 m=997 ticks=1 c0=3 cr=5 cl=0 bias=7 seed=11 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --kind)  kind="$2"; shift 2 ;;
      --w)     w="$2"; shift 2 ;;
      --h)     h="$2"; shift 2 ;;
      --m)     m="$2"; shift 2 ;;
      --ticks) ticks="$2"; shift 2 ;;
      --c0)    c0="$2"; shift 2 ;;
      --cr)    cr="$2"; shift 2 ;;
      --cl)    cl="$2"; shift 2 ;;
      --bias)  bias="$2"; shift 2 ;;
      --seed)  seed="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "spirv: unknown option $1" ;;
    esac
  done

  local tmpd
  tmpd="$(make_tmpd hsc_spv)"

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" > "$tmpd/prog.hny"
  printf '\nhsc_cli_ir = hsi_ir_make(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)\nhsc_cli_bin = hsv_emit_spv(hsc_cli_ir)\nask bytes(hsc_cli_bin at [0], hsc_cli_bin at [1])\n' \
    "$(hny_num "$kind")" "$(hny_num "$w")" "$(hny_num "$h")" "$(hny_num "$m")" "$(hny_num "$ticks")" \
    "$(hny_num "$c0")" "$(hny_num "$cr")" "$(hny_num "$cl")" "$(hny_num "$bias")" "$(hny_num "$seed")" >> "$tmpd/prog.hny"

  if [[ -n "$out" ]]; then
    mkdir -p "$(dirname "$out")"
    "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  else
    "$HNY" run "$tmpd/prog.hny" --bytes
  fi
}

cmd_elf_x86() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"

  local m=1000003 ticks=1000 c0=3 bias=5 seed=7 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --m)     m="$2"; shift 2 ;;
      --ticks) ticks="$2"; shift 2 ;;
      --c0)    c0="$2"; shift 2 ;;
      --bias)  bias="$2"; shift 2 ;;
      --seed)  seed="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "elf-x86: unknown option $1" ;;
    esac
  done
  [[ -n "$out" ]] || die "elf-x86: -o <out.elf> is required"

  local tmpd
  tmpd="$(make_tmpd hsc_x86)"

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" > "$tmpd/prog.hny"
  printf '\nhsc_cli_ir = hsi_ir_affine(%s, %s, %s, %s, %s)\nhsc_cli_bin = hss_emit_x86_jump_elf(hsc_cli_ir)\nask bytes(hsc_cli_bin at [0], hsc_cli_bin at [1])\n' \
    "$(hny_num "$m")" "$(hny_num "$ticks")" "$(hny_num "$c0")" "$(hny_num "$bias")" "$(hny_num "$seed")" >> "$tmpd/prog.hny"

  mkdir -p "$(dirname "$out")"
  "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  chmod +x "$out"
}

cmd_elf_avx2() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"

  local c0=3 bias=5 lanes="1,2,3,4,5,6,7,8" out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --c0)    c0="$2"; shift 2 ;;
      --bias)  bias="$2"; shift 2 ;;
      --lanes) lanes="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "elf-avx2: unknown option $1" ;;
    esac
  done
  [[ -n "$out" ]] || die "elf-avx2: -o <out.elf> is required"

  local IFS=','
  read -r -a larr <<< "$lanes"
  unset IFS
  (( ${#larr[@]} == 8 )) || die "elf-avx2: --lanes requires exactly 8 comma-separated integers"

  local tmpd
  tmpd="$(make_tmpd hsc_avx2)"

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" > "$tmpd/prog.hny"
  printf '\nhsc_cli_bin = hss_emit_x86_avx2_elf(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)\nask bytes(hsc_cli_bin at [0], hsc_cli_bin at [1])\n' \
    "$(hny_num "$c0")" "$(hny_num "$bias")" \
    "$(hny_num "${larr[0]}")" "$(hny_num "${larr[1]}")" "$(hny_num "${larr[2]}")" "$(hny_num "${larr[3]}")" \
    "$(hny_num "${larr[4]}")" "$(hny_num "${larr[5]}")" "$(hny_num "${larr[6]}")" "$(hny_num "${larr[7]}")" >> "$tmpd/prog.hny"

  mkdir -p "$(dirname "$out")"
  "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  chmod +x "$out"
}

cmd_elf_riscv() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"

  local w=8 m=997 c0=3 bias=5 seed=1 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --w)    w="$2"; shift 2 ;;
      --m)    m="$2"; shift 2 ;;
      --c0)   c0="$2"; shift 2 ;;
      --bias) bias="$2"; shift 2 ;;
      --seed) seed="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "elf-riscv: unknown option $1" ;;
    esac
  done
  [[ -n "$out" ]] || die "elf-riscv: -o <out.elf> is required"

  local tmpd
  tmpd="$(make_tmpd hsc_rv)"

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" > "$tmpd/prog.hny"
  printf '\nhsc_cli_ir = hsi_ir_stencil(%s, 1, %s, 1, %s, 0, 0, %s, %s)\nhsc_cli_bin = hss_emit_riscv_rvv_elf(hsc_cli_ir)\nask bytes(hsc_cli_bin at [0], hsc_cli_bin at [1])\n' \
    "$(hny_num "$w")" "$(hny_num "$m")" "$(hny_num "$c0")" "$(hny_num "$bias")" "$(hny_num "$seed")" >> "$tmpd/prog.hny"

  mkdir -p "$(dirname "$out")"
  "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  chmod +x "$out"
}

cmd_netlist() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"

  local kind=1 w=16 h=1 m=997 ticks=1000 c0=3 cr=5 cl=7 bias=11 seed=13 out="" summary=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --kind)    kind="$2"; shift 2 ;;
      --w)       w="$2"; shift 2 ;;
      --h)       h="$2"; shift 2 ;;
      --m)       m="$2"; shift 2 ;;
      --ticks)   ticks="$2"; shift 2 ;;
      --c0)      c0="$2"; shift 2 ;;
      --cr)      cr="$2"; shift 2 ;;
      --cl)      cl="$2"; shift 2 ;;
      --bias)    bias="$2"; shift 2 ;;
      --seed)    seed="$2"; shift 2 ;;
      --summary) summary=1; shift ;;
      -o|--out)  out="$2"; shift 2 ;;
      *) die "netlist: unknown option $1" ;;
    esac
  done

  local tmpd
  tmpd="$(make_tmpd hsc_net)"

  local fn="hsn_emit_verilog"
  if (( summary == 1 )); then
    fn="hsn_emit_gate_summary"
  fi

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_netlist.hny" > "$tmpd/prog.hny"
  printf '\nhsc_cli_ir = hsi_ir_make(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)\nask bytes(%s(hsc_cli_ir))\n' \
    "$(hny_num "$kind")" "$(hny_num "$w")" "$(hny_num "$h")" "$(hny_num "$m")" "$(hny_num "$ticks")" \
    "$(hny_num "$c0")" "$(hny_num "$cr")" "$(hny_num "$cl")" "$(hny_num "$bias")" "$(hny_num "$seed")" "$fn" >> "$tmpd/prog.hny"

  if [[ -n "$out" ]]; then
    mkdir -p "$(dirname "$out")"
    "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  else
    "$HNY" run "$tmpd/prog.hny" --bytes
  fi
}

cmd_dispatch() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"

  [[ $# -ge 1 ]] || die "usage: honeyspeakc.sh dispatch \"<sanskrit_term>\" [--w W ...]"
  local term="$1"
  shift

  # Reject embedded double-quotes or newlines (Honey V1 strings have no backslash escapes)
  if [[ "$term" == *\"* || "$term" == *$'\n'* ]]; then
    die "dispatch: term must not contain double quotes or newlines"
  fi

  local kind=1 w=16 h=1 m=997 ticks=1000 c0=3 cr=5 cl=7 bias=11 seed=13
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --kind)  kind="$2"; shift 2 ;;
      --w)     w="$2"; shift 2 ;;
      --h)     h="$2"; shift 2 ;;
      --m)     m="$2"; shift 2 ;;
      --ticks) ticks="$2"; shift 2 ;;
      --c0)    c0="$2"; shift 2 ;;
      --cr)    cr="$2"; shift 2 ;;
      --cl)    cl="$2"; shift 2 ;;
      --bias)  bias="$2"; shift 2 ;;
      --seed)  seed="$2"; shift 2 ;;
      *) die "dispatch: unknown option $1" ;;
    esac
  done

  local tmpd
  tmpd="$(make_tmpd hsc_disp)"

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_netlist.hny" > "$tmpd/prog.hny"
  printf '\nhsc_cli_ir = hsi_ir_make(%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)\nask bytes(hsn_dispatch("%s", hsc_cli_ir))\n' \
    "$(hny_num "$kind")" "$(hny_num "$w")" "$(hny_num "$h")" "$(hny_num "$m")" "$(hny_num "$ticks")" \
    "$(hny_num "$c0")" "$(hny_num "$cr")" "$(hny_num "$cl")" "$(hny_num "$bias")" "$(hny_num "$seed")" "$term" >> "$tmpd/prog.hny"

  "$HNY" run "$tmpd/prog.hny" --bytes
  printf '\n'
}

cmd_self_host() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"

  local tmpd
  tmpd="$(make_tmpd hsc_selfhost)"

  local stage0="$tmpd/stage0.hny"
  local stage0_run="$tmpd/stage0_run.hny"
  local stage1="$tmpd/stage1.hny"
  local stage2="$tmpd/stage2.hny"
  local rtl0="$tmpd/rtl_stage0.v"
  local rtl1="$tmpd/rtl_stage1.v"
  local rtl2="$tmpd/rtl_stage2.v"

  : > "$stage0"
  local loaded=0 ln
  while IFS= read -r ln; do
    ln="${ln%$'\r'}"
    [[ -z "$ln" || "$ln" == \#* ]] && continue
    if [[ -f "$ROOT/$ln" ]]; then
      cat "$ROOT/$ln" >> "$stage0"
      printf '\n' >> "$stage0"
      loaded=$((loaded + 1))
    fi
  done < "$ROOT/libs.list"

  local entry='bytes(hsn_emit_verilog(hsi_ir_stencil(16, 1, 997, 1000, 3, 5, 7, 11, 13)))'

  # Stage 0 compilation of Verilog netlist
  cat "$stage0" > "$stage0_run"
  printf '\nask %s\n' "$entry" >> "$stage0_run"
  "$HNY" run "$stage0_run" --bytes > "$rtl0"

  # Stage 0 -> Stage 1 (tree-shake honeyspeakc itself for hsn_emit_verilog)
  run_treeshake_awk "$stage0" "$entry" "$stage1" "$tmpd/st1.stats"
  "$HNY" run "$stage1" --bytes > "$rtl1"

  # Stage 1 -> Stage 2 (tree-shake Stage 1 again to prove fixed point)
  run_treeshake_awk "$stage1" "$entry" "$stage2" "$tmpd/st2.stats"
  "$HNY" run "$stage2" --bytes > "$rtl2"

  local b0 b1 b2 d0 d1 d2 sha_s1 sha_s2 sha_r0 sha_r1 sha_r2
  b0="$(wc -c < "$stage0" | tr -d '[:space:]')"
  b1="$(wc -c < "$stage1" | tr -d '[:space:]')"
  b2="$(wc -c < "$stage2" | tr -d '[:space:]')"
  read -r d0 d1 < "$tmpd/st1.stats"
  read -r _  d2 < "$tmpd/st2.stats"

  sha_s1="$(sha256sum "$stage1" | awk '{print $1}')"
  sha_s2="$(sha256sum "$stage2" | awk '{print $1}')"
  sha_r0="$(sha256sum "$rtl0" | awk '{print $1}')"
  sha_r1="$(sha256sum "$rtl1" | awk '{print $1}')"
  sha_r2="$(sha256sum "$rtl2" | awk '{print $1}')"

  printf 'SELF_HOST_STAGES: libs_loaded=%s stage0_bytes=%s stage1_bytes=%s stage2_bytes=%s stage0_defs=%s stage1_defs=%s stage2_defs=%s\n' \
    "$loaded" "$b0" "$b1" "$b2" "$d0" "$d1" "$d2"
  printf 'STAGE1_SHA256=%s\n' "$sha_s1"
  printf 'STAGE2_SHA256=%s\n' "$sha_s2"
  printf 'RTL_STAGE0_SHA256=%s\n' "$sha_r0"
  printf 'RTL_STAGE1_SHA256=%s\n' "$sha_r1"
  printf 'RTL_STAGE2_SHA256=%s\n' "$sha_r2"

  [[ "$sha_s1" == "$sha_s2" ]] || die "SELF_HOST_FAIL: Stage 1 != Stage 2 ($sha_s1 != $sha_s2)"
  [[ "$sha_r0" == "$sha_r1" && "$sha_r1" == "$sha_r2" ]] || die "SELF_HOST_FAIL: emitted RTL differs across stages"
  [[ -s "$rtl1" ]] || die "SELF_HOST_FAIL: empty emitted Verilog RTL"

  printf 'SELF_HOST_FIXED_POINT_OK: Stage1==Stage2 AND RTL(Stage0)==RTL(Stage1)==RTL(Stage2)\n'
}

main() {
  if [[ $# -lt 1 ]]; then
    usage
    exit 1
  fi
  local cmd="$1"
  shift
  case "$cmd" in
    version|--version|-V) cmd_version "$@" ;;
    treeshake)            cmd_treeshake "$@" ;;
    jump)                 cmd_jump "$@" ;;
    spirv)                cmd_spirv "$@" ;;
    elf-x86)              cmd_elf_x86 "$@" ;;
    elf-avx2)             cmd_elf_avx2 "$@" ;;
    elf-riscv)            cmd_elf_riscv "$@" ;;
    netlist)              cmd_netlist "$@" ;;
    dispatch)             cmd_dispatch "$@" ;;
    self-host)            cmd_self_host "$@" ;;
    graphify)             exec "$ROOT/build_graphify.sh" "$@" ;;
    help|-h|--help)       usage ;;
    *)                    die "unknown subcommand: $cmd (try 'help')" ;;
  esac
}

main "$@"
