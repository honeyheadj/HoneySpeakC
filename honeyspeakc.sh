#!/usr/bin/env bash
# HoneySpeakC (`मधुवाक्संकलकः`) v1.4.0 — Sovereign Single-Source Self-Hosted Compiler CLI
# Pure Bash + POSIX awk + stock Honey V1 (`~/bin/hny` Law-L1 referee) + 10 self-hosted native ELFs ONLY.
# ZERO Rust, ZERO C, ZERO LLVM/Cranelift, ZERO Python, ZERO JavaScript.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
HS_ROOT="${HONEYSPEAK_ROOT:-/home/kingchipo/AGDEV/honeyspeak}"
HSW_ROOT="${HONEYSWARM_ROOT:-/home/kingchipo/AGDEV/HoneySwarm}"
HSC_VER="v$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo '1.0.0')"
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
  cat <<EOF
HoneySpeakC (\`मधुवाक्संकलकः\`) ${HSC_VER} — 19-Layer Pure HoneySpeak Self-Hosted Compiler CLI
Usage:
  honeyspeakc.sh version
  honeyspeakc.sh compile <file.hny_or_source> -o <out.elf> [--allow-until] [--no-desugar] [--verify] [--run] [-- arg1 ...]
  honeyspeakc.sh desugar <in.hny> [-o <out.hny>]
  honeyspeakc.sh diag <in.hny> [display_name]
  honeyspeakc.sh check-syntax <in.hny> [display_name]
  honeyspeakc.sh imports <in.hny>
  honeyspeakc.sh silicon-ast <in.hny | --src '...'> --target <ir|spirv|spirv-full|avx2|verilog|eval|all> [-o <out>]
  honeyspeakc.sh talk-build <out_server.elf> [--leak]
  honeyspeakc.sh check <file.hny | --orders N | --check-know | --check-crystal | --quasicrystal | --primes | --standing> ...
  honeyspeakc.sh compile-sanskrit --target <sandhi|meter|rupa|word|digest|wav|export|esfr> -o <out.elf> [--verify]
  honeyspeakc.sh build-compiler [--stage0] [--verify]
  honeyspeakc.sh build-silicon [-o <out/hsc_silicon.elf>] [--verify]
  honeyspeakc.sh build-treeshaker [-o <out/hsc_treeshake.elf>] [--verify]
  honeyspeakc.sh build-auditor [-o <out/hsc_audit_stepping.elf>] [--verify]
  honeyspeakc.sh build-witness [-o <out/hsc_witness.elf>] [--verify]
  honeyspeakc.sh build-graphify [-o <out/hsc_graphify.elf>] [--verify]
  honeyspeakc.sh build-desugar [-o <out/hsc_desugar.elf>] [--verify]
  honeyspeakc.sh build-unified-silicon [-o <out/hsc_unified_silicon.elf>] [--verify]
  honeyspeakc.sh build-talk [-o <out/hsc_talk_builder.elf>] [--verify]
  honeyspeakc.sh build-checker [-o <out/hsc_check.elf>] [--verify]
  honeyspeakc.sh build-all [--verify]
  honeyspeakc.sh treeshake <bundle.hny> <entry_expr> -o <out.hny> [--verify]
  honeyspeakc.sh parse "<source_or_sanskrit_directive>" [--emit ir|classify|jump|spirv|verilog] [-o out]
  honeyspeakc.sh compile-witness <hsk_str_or_file> [-o out.hny] [--emit-hsk out.hsk] [--verify]
  honeyspeakc.sh jump --kind <1..4> [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S] [-o out.hny]
  honeyspeakc.sh spirv [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S --kind K] [-o out.spv]
  honeyspeakc.sh elf-x86 [--m M --ticks T --c0 A --bias B --seed S] -o <out.elf>
  honeyspeakc.sh elf-avx2 [--c0 A --bias B --lanes l0,l1,l2,l3,l4,l5,l6,l7] -o <out.elf>
  honeyspeakc.sh elf-riscv [--w W --m M --c0 A --bias B --seed S] -o <out.elf>
  honeyspeakc.sh netlist [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S --kind K] [-o out.v] [--summary]
  honeyspeakc.sh crt --target <hny|x86|spv> [--p1 P1 --p2 P2 --p3 P3 --a A --b B --seed S --ticks T --w W --c0 C0 --cr CR --bias B] [-o out]
  honeyspeakc.sh hex --target <hny|spv|verilog> [--w W --h H --m M --ticks T --c0 C0 --cn CN --seed S] [-o out]
  honeyspeakc.sh pca31 [--sq A --hex B --ten C] -o <out.elf>
  honeyspeakc.sh steel-bar --n <even_4..2048> [-o out.hny]
  honeyspeakc.sh wheel --k <5|6|7> -o <out.elf>
  honeyspeakc.sh judge-elf --m1 M1 --r1 R1 --m2 M2 --r2 R2 --q Q -o <out.elf>
  honeyspeakc.sh rtl-equiv [--m M --c0 C0 --cr CR --cl CL --seed S]
  honeyspeakc.sh model-physics --target <hny|cpe-avx2|ew-x86|cpe-spv> [--mode 1..3 --a1 A1 --a2 A2 --p1 P1 --p2 P2 --n N --w W --delta D] [-o out]
  honeyspeakc.sh scout-silicon --target <fermat-x86|wheel-avx2|scout-spv|holo-x86|holonomy-x86|snf-x86|ico-x86|ico-spv|holonomy-spv> [--base N --count C --w W --r-sq R2] -o <out>
  honeyspeakc.sh unify-summary [--live]
  honeyspeakc.sh unify-shake "<entry_expr>" -o <out.hny> [--verify]
  honeyspeakc.sh dispatch "<sanskrit_term>" [--w W --h H --m M --ticks T --c0 A --cr R --cl L --bias B --seed S --kind K]
  honeyspeakc.sh self-host
  honeyspeakc.sh audit-stepping [--strict] [--json] [--c7-check] [--ecosystem] [TARGET...]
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

# Self-hosted native x86-64 tree-shaker hot path (`out/hsc_treeshake.elf`, compiled from `progs/treeshaker.hny`).
# Falls back to reference `run_treeshake_awk` during bootstrap or when `HSC_TREESHAKE_ENGINE=awk`.
run_treeshake_fast() {
  local bundle="$1" entry_expr="$2" out_file="$3" stats_file="$4"
  local nat_bin="${HSC_TREESHAKE_BIN:-$ROOT/out/hsc_treeshake.elf}"
  if [[ "${HSC_TREESHAKE_ENGINE:-auto}" != "awk" && -x "$nat_bin" ]]; then
    if "$nat_bin" "$bundle" "$entry_expr" "$out_file" "$stats_file" >/dev/null 2>&1 && [[ -s "$out_file" && -s "$stats_file" ]]; then
      return 0
    fi
  fi
  run_treeshake_awk "$bundle" "$entry_expr" "$out_file" "$stats_file"
}

cmd_build_treeshaker() {
  local out_bin="$ROOT/out/hsc_treeshake.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-treeshaker: unknown option $1" ;;
    esac
  done
  local prog="$ROOT/progs/treeshaker.hny"
  [[ -f "$prog" ]] || die "missing pure-HoneySpeak tree-shaker source: $prog"
  cmd_compile "$prog" -o "$out_bin"
  if (( verify == 1 )); then
    local tmpd
    tmpd="$(make_tmpd hsc_ts_ver)"
    cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_treeshake.hny" "$ROOT/src/hsc_jump_lower.hny" \
        "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" > "$tmpd/b.hny"
    local entry='hsn_emit_verilog(hsi_ir_stencil(16, 997, 3, 5, 7, 11, 13))'
    run_treeshake_awk "$tmpd/b.hny" "$entry" "$tmpd/awk.hny" "$tmpd/awk.st"
    "$out_bin" "$tmpd/b.hny" "$entry" "$tmpd/nat.hny" "$tmpd/nat.st" >/dev/null
    cmp -s "$tmpd/awk.hny" "$tmpd/nat.hny" || die "build-treeshaker: native output differs from reference AWK!"
    cmp -s "$tmpd/awk.st" "$tmpd/nat.st"   || die "build-treeshaker: native stats differ from reference AWK!"
    printf 'TREESHAKER_SELF_HOST_OK: bin=%s sha256_match_awk=1 stats=(%s)\n' "$out_bin" "$(tr -d '\n' < "$tmpd/nat.st")"
  fi
}

# Self-hosted native C1..C12 Silicon / SPIR-V / Verilog / Jump / Dispatch compiler (`out/hsc_silicon.elf`).
# Honors `HSC_SILICON_ENGINE=auto|native|hny` and `HSC_SILICON_BIN`.
hsc_use_silicon() {
  local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
  [[ "${HSC_SILICON_ENGINE:-auto}" != "hny" && -x "$sbin" ]]
}

cmd_build_silicon() {
  local out_bin="$ROOT/out/hsc_silicon.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-silicon: unknown option $1" ;;
    esac
  done
  local drv="$ROOT/progs/hsc_silicon_cli.hny"
  [[ -f "$drv" ]] || die "missing pure-HoneySpeak silicon CLI driver: $drv"
  local tmpd
  tmpd="$(make_tmpd hsc_bsil)"
  local ln
  : > "$tmpd/all.hny"
  while IFS= read -r ln; do
    ln="${ln%$'\r'}"
    [[ -z "$ln" || "$ln" == \#* ]] && continue
    [[ -f "$ROOT/$ln" ]] && { cat "$ROOT/$ln" >> "$tmpd/all.hny"; printf '\n' >> "$tmpd/all.hny"; }
  done < "$ROOT/libs.list"
  cat "$drv" >> "$tmpd/all.hny"
  run_treeshake_fast "$tmpd/all.hny" 'bytes(hscli_main())' "$tmpd/sil_min.hny" "$tmpd/sil.st"
  cmd_compile "$tmpd/sil_min.hny" --allow-until -o "$out_bin"
  if (( verify == 1 )); then
    "$out_bin" spirv 1 256 1 997 1 3 5 0 7 11 > "$tmpd/nat_spv.bin"
    HSC_SILICON_ENGINE=hny "$ROOT/honeyspeakc.sh" spirv --w 256 --m 997 --c0 3 --cr 5 --bias 7 -o "$tmpd/hny_spv.bin"
    cmp -s "$tmpd/nat_spv.bin" "$tmpd/hny_spv.bin" || die "build-silicon: SPIR-V mismatch vs hny!"
    "$out_bin" elf-x86 1000003 1000000000000 3 5 7 > "$tmpd/nat_x86.elf"
    HSC_SILICON_ENGINE=hny "$ROOT/honeyspeakc.sh" elf-x86 --m 1000003 --ticks 1000000000000 --c0 3 --bias 5 --seed 7 -o "$tmpd/hny_x86.elf"
    cmp -s "$tmpd/nat_x86.elf" "$tmpd/hny_x86.elf" || die "build-silicon: x86 ELF mismatch vs hny!"
    "$out_bin" hex-spv 8 8 997 3 2 > "$tmpd/nat_hex.spv"
    HSC_SILICON_ENGINE=hny "$ROOT/honeyspeakc.sh" hex --target spv --w 8 --h 8 --m 997 --c0 3 --cn 2 -o "$tmpd/hny_hex.spv"
    cmp -s "$tmpd/nat_hex.spv" "$tmpd/hny_hex.spv" || die "build-silicon: 2D Hex SPIR-V mismatch vs hny!"
    local d_nat d_hny
    d_nat="$("$out_bin" dispatch "यन्त्रसंकलकः")"
    d_hny="$(HSC_SILICON_ENGINE=hny "$ROOT/honeyspeakc.sh" dispatch "यन्त्रसंकलकः")"
    [[ "$d_nat" == "$d_hny" && -n "$d_nat" ]] || die "build-silicon: dispatch mismatch vs hny!"
    printf 'SILICON_SELF_HOST_OK: bin=%s bytes=%s stats=(%s) parity_hny=1 spv_sha=%s\n' \
      "$out_bin" "$(stat -c '%s' "$out_bin")" "$(tr -d '\n' < "$tmpd/sil.st")" "$(sha256sum "$tmpd/nat_spv.bin" | awk '{print $1}')"
  fi
}

cmd_build_desugar() {
  local out_bin="$ROOT/out/hsc_desugar.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-desugar: unknown option $1" ;;
    esac
  done
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_desugar.hny"
  local drv="$ROOT/progs/hsc_desugar_cli.hny"
  [[ -f "$drv" ]] || die "missing pure-HoneySpeak C16 desugar CLI: $drv"
  local tmpd
  tmpd="$(make_tmpd hsc_bdesug)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_desugar.hny" "$drv" > "$tmpd/c16_b.hny"
  cmd_compile "$tmpd/c16_b.hny" --no-desugar -o "$out_bin"
  if (( verify == 1 )); then
    printf 'कार्यम् f(x) = स्थापय t = x + 1 अन्तः यदि t > 5 तर्हि t * 2 अन्यथा t\nपृच्छ f(7)\n' > "$tmpd/d.hny"
    printf 'kāryam f(x) = sthāpaya t = x + 1 antaḥ yadi t > 5 tarhi t * 2 anyathā t\npṛccha f(7)\n' > "$tmpd/i.hny"
    "$out_bin" --desugar "$tmpd/d.hny" "$tmpd/d_out.hny" >/dev/null
    "$out_bin" --desugar "$tmpd/i.hny" "$tmpd/i_out.hny" >/dev/null
    cmp -s "$tmpd/d_out.hny" "$tmpd/i_out.hny" || die "build-desugar: Deva != IAST lowered output!"
    local hv
    hv="$("$HNY" run "$tmpd/d_out.hny" --values | tr -d '[:space:]')"
    [[ "$hv" == "16" ]] || die "build-desugar: lowered hny result=$hv (expected 16)"
    printf 'DESUGAR_SELF_HOST_OK: bin=%s bytes=%s deva_eq_iast=1 hny_val=%s\n' "$out_bin" "$(stat -c '%s' "$out_bin")" "$hv"
  fi
}

cmd_build_unified_silicon() {
  local out_bin="$ROOT/out/hsc_unified_silicon.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-unified-silicon: unknown option $1" ;;
    esac
  done
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_unified_silicon.hny"
  local drv="$ROOT/progs/hsc_unified_silicon_cli.hny"
  [[ -f "$drv" ]] || die "missing pure-HoneySpeak C17 unified silicon CLI: $drv"
  local tmpd
  tmpd="$(make_tmpd hsc_busil)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_unified_silicon.hny" "$drv" > "$tmpd/c17_b.hny"
  cmd_compile "$tmpd/c17_b.hny" --no-desugar -o "$out_bin"
  if (( verify == 1 )); then
    "$out_bin" --src 'कार्यम् f(u) = यदि u > 10 तर्हि u * 2 अन्यथा u + अनुदिशम्(u, 1) + 5' --target avx2 -o "$tmpd/k3.elf" >/dev/null
    chmod +x "$tmpd/k3.elf"
    local k3_out
    k3_out="$("$tmpd/k3.elf")"
    [[ "$k3_out" == "[7, 9, 11, 13, 15, 17, 19, 21]" ]] || die "build-unified-silicon: AVX2 output mismatch: $k3_out"
    "$out_bin" --src 'कार्यम् f(u) = यदि u > 10 तर्हि u * 2 अन्यथा u + अनुदिशम्(u, 1) + 5' --target spirv -o "$tmpd/k3.spv" >/dev/null
    [[ -s "$tmpd/k3.spv" ]] || die "build-unified-silicon: empty SPIR-V output"
    printf 'UNIFIED_SILICON_SELF_HOST_OK: bin=%s bytes=%s avx2_lanes=%s spv_bytes=%s\n' \
      "$out_bin" "$(stat -c '%s' "$out_bin")" "$k3_out" "$(stat -c '%s' "$tmpd/k3.spv")"
  fi
}

cmd_build_talk() {
  local out_bin="$ROOT/out/hsc_talk_builder.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-talk: unknown option $1" ;;
    esac
  done
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_runtime_talk.hny"
  local drv="$ROOT/progs/hsc_talk_demo.hny"
  [[ -f "$drv" ]] || die "missing pure-HoneySpeak C18 talk demo builder: $drv"
  local tmpd
  tmpd="$(make_tmpd hsc_btalk)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$drv" > "$tmpd/c18_b.hny"
  cmd_compile "$tmpd/c18_b.hny" --no-desugar -o "$out_bin"
  if (( verify == 1 )); then
    "$out_bin" "$tmpd/talk_srv.elf" >/dev/null
    chmod +x "$tmpd/talk_srv.elf"
    local tout
    tout="$(printf 'PING\nADD 19 23\nALLOC 1024\nSTATS\nQUIT\n' | "$tmpd/talk_srv.elf")"
    grep -q 'PONG0 end' <<< "$tout" && grep -q '420 end' <<< "$tout" && grep -q '3,0,3,1048576' <<< "$tout" || die "build-talk: server verify failed: $tout"
    printf 'TALK_SELF_HOST_OK: builder=%s server_bytes=%s arena_reclaimed=1\n' "$out_bin" "$(stat -c '%s' "$tmpd/talk_srv.elf")"
  fi
}

cmd_build_checker() {
  local out_bin="$ROOT/out/hsc_check.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-checker: unknown option $1" ;;
    esac
  done
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_epistemic_engine.hny"
  local drv="$ROOT/progs/hsc_check_cli.hny"
  [[ -f "$drv" ]] || die "missing pure-HoneySpeak C19 epistemic checker CLI: $drv"
  local tmpd
  tmpd="$(make_tmpd hsc_bchk)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_epistemic_engine.hny" "$drv" > "$tmpd/c19_b.hny"
  cmd_compile "$tmpd/c19_b.hny" --no-desugar -o "$out_bin"
  if (( verify == 1 )); then
    local qout cout
    qout="$("$out_bin" --quasicrystal twelve 2)"
    grep -q 'rotations=\[1, 2, 3, 4, 6, 12\]' <<< "$qout" || die "build-checker: quasicrystal verify failed: $qout"
    cout="$("$out_bin" --orders 12 --assert-pass "$ROOT/src/hsc_ir.hny")"
    grep -q 'ADMITTED' <<< "$cout" || die "build-checker: --orders 12 verify failed: $cout"
    printf 'CHECKER_SELF_HOST_OK: bin=%s bytes=%s quasicrystal=ok orders12=ADMITTED\n' "$out_bin" "$(stat -c '%s' "$out_bin")"
  fi
}

cmd_desugar() {
  local dbin="${HSC_DESUGAR_BIN:-$ROOT/out/hsc_desugar.elf}"
  [[ -x "$dbin" ]] || cmd_build_desugar >/dev/null
  local in_f="" out_f="" do_res=0
  local -a lib_args=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out)     out_f="${2:?missing path after $1}"; shift 2 ;;
      --resolve)    do_res=1; shift ;;
      --lib-dir|-I) lib_args+=(--lib-dir "${2:?missing dir after $1}"); shift 2 ;;
      *) if [[ -z "$in_f" ]]; then in_f="$1"; elif [[ -z "$out_f" ]]; then out_f="$1"; else die "desugar: unexpected arg $1"; fi; shift ;;
    esac
  done
  [[ -n "$in_f" ]] || die "usage: honeyspeakc.sh desugar <in.hny> [--resolve] [--lib-dir <dir>]... [-o <out.hny>]"
  local mode_flag="--desugar"
  (( do_res == 1 )) && mode_flag="--resolve"
  local -a cmd=("$dbin" "$mode_flag" "$in_f")
  (( ${#lib_args[@]} > 0 )) && cmd+=("${lib_args[@]}")
  [[ -n "$out_f" ]] && cmd+=(-o "$out_f")
  "${cmd[@]}"
}

cmd_resolve() {
  cmd_desugar --resolve "$@"
}

cmd_diag() {
  local dbin="${HSC_DESUGAR_BIN:-$ROOT/out/hsc_desugar.elf}"
  [[ -x "$dbin" ]] || cmd_build_desugar >/dev/null
  [[ $# -ge 1 ]] || die "usage: honeyspeakc.sh diag <in.hny> [display_name]"
  "$dbin" --diag "$@"
}

cmd_check_syntax() {
  local dbin="${HSC_DESUGAR_BIN:-$ROOT/out/hsc_desugar.elf}"
  [[ -x "$dbin" ]] || cmd_build_desugar >/dev/null
  [[ $# -ge 1 ]] || die "usage: honeyspeakc.sh check-syntax <in.hny> [display_name]"
  "$dbin" --check-syntax "$@"
}

cmd_imports() {
  local dbin="${HSC_DESUGAR_BIN:-$ROOT/out/hsc_desugar.elf}"
  [[ -x "$dbin" ]] || cmd_build_desugar >/dev/null
  [[ $# -ge 1 ]] || die "usage: honeyspeakc.sh imports <in.hny>"
  "$dbin" --imports "$@"
}

cmd_silicon_ast() {
  local ubin="${HSC_UNIFIED_SILICON_BIN:-$ROOT/out/hsc_unified_silicon.elf}"
  [[ -x "$ubin" ]] || cmd_build_unified_silicon >/dev/null
  local out_elf="" is_avx2=0 prev=""
  for a in "$@"; do
    [[ "$prev" == "-o" || "$prev" == "--out" ]] && out_elf="$a"
    [[ "$prev" == "--target" && "$a" == "avx2" ]] && is_avx2=1
    prev="$a"
  done
  "$ubin" "$@"
  if (( is_avx2 == 1 )) && [[ -n "$out_elf" && -f "$out_elf" ]]; then
    chmod +x "$out_elf" 2>/dev/null || true
  fi
}

cmd_talk_build() {
  local tbin="${HSC_TALK_BIN:-$ROOT/out/hsc_talk_builder.elf}"
  [[ -x "$tbin" ]] || cmd_build_talk >/dev/null
  [[ $# -ge 1 ]] || die "usage: honeyspeakc.sh talk-build <out_server.elf> [--leak]"
  "$tbin" "$@"
  chmod +x "$1" 2>/dev/null || true
}

cmd_check() {
  local cbin="${HSC_CHECK_BIN:-$ROOT/out/hsc_check.elf}"
  [[ -x "$cbin" ]] || cmd_build_checker >/dev/null
  "$cbin" "$@"
}

cmd_build_talk_compiler() {
  local out_bin="$ROOT/out/hsc_talk_compile.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-talk-compiler: unknown option $1" ;;
    esac
  done
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_runtime_talk.hny"
  require_lib "$ROOT/src/hsc_epistemic_native.hny"
  require_lib "$ROOT/src/hsc_native_x86.hny"
  local cli="$ROOT/progs/hsc_talk_compile_cli.hny"
  [[ -f "$cli" ]] || die "missing pure-HoneySpeak general --talk compiler CLI: $cli"
  local tmpd
  tmpd="$(make_tmpd hsc_btc)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" \
      "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" \
      "$cli" > "$tmpd/tc_raw.hny"
  run_treeshake_fast "$tmpd/tc_raw.hny" 'htc_talk_main' "$tmpd/tc_min.hny" "$tmpd/tc.st"
  sed -i '/^ask /d' "$tmpd/tc_min.hny"
  grep -E '^ask ' "$cli" >> "$tmpd/tc_min.hny"
  cmd_compile "$tmpd/tc_min.hny" --allow-until --no-desugar -o "$out_bin"
  if (( verify == 1 )); then
    printf 'TBL = [10, 20, 30]\nadd2(a, b) = a + b\nchk_p(n) = is_prime(n)\n' > "$tmpd/t.hny"
    "$out_bin" "$tmpd/t.hny" "$tmpd/t_srv.elf" 0 1024 1 >/dev/null
    chmod +x "$tmpd/t_srv.elf"
    local out
    out="$(printf 'PING\nCALL TBL\nCALL add2 -42 100\nCALL chk_p 1000000007\nSTATS\nQUIT\n' | "$tmpd/t_srv.elf")"
    grep -q 'PONG0 end' <<< "$out" && grep -q '\[10, 20, 30\]0 end' <<< "$out" && grep -q '580 end' <<< "$out" && grep -q '10 end' <<< "$out" \
      || die "build-talk-compiler: verify failed: $out"
    printf 'TALK_COMPILER_SELF_HOST_OK: bin=%s bytes=%s\n' "$out_bin" "$(stat -c '%s' "$out_bin")"
  fi
}

cmd_build_all() {
  local verify_flag=()
  [[ "${1:-}" == "--verify" ]] && verify_flag=(--verify)
  cmd_build_compiler
  cmd_build_treeshaker "${verify_flag[@]}"
  cmd_build_auditor "${verify_flag[@]}"
  cmd_build_witness "${verify_flag[@]}"
  cmd_build_graphify "${verify_flag[@]}"
  cmd_build_silicon "${verify_flag[@]}"
  cmd_build_desugar "${verify_flag[@]}"
  cmd_build_unified_silicon "${verify_flag[@]}"
  cmd_build_talk "${verify_flag[@]}"
  cmd_build_talk_compiler "${verify_flag[@]}"
  cmd_build_checker "${verify_flag[@]}"
  printf 'BUILD_ALL_OK: elfs=11/11 dir=%s\n' "$ROOT/out"
}

cmd_build_witness() {
  local out_bin="$ROOT/out/hsc_witness.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-witness: unknown option $1" ;;
    esac
  done
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_parser.hny"
  require_lib "$ROOT/src/hsc_witness_compiler.hny"
  local tmpd
  tmpd="$(make_tmpd hsc_bwit)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_parser.hny" "$ROOT/src/hsc_witness_compiler.hny" > "$tmpd/c13_b.hny"
  local entry='bytes(hsx_compile_bundle([arg_str(1), read_file(arg_str(2))] at [(argc() >= 2) * (arg_str(1) == "--file")]))'
  run_treeshake_fast "$tmpd/c13_b.hny" "$entry" "$tmpd/c13_min.hny" "$tmpd/c13.st"
  cmd_compile "$tmpd/c13_min.hny" --allow-until -o "$out_bin"
  if (( verify == 1 )); then
    local w_deva='प्रमेयम् द्विमूलयोगः 100000 11 99989 सिद्धम् ।'
    local w_iast='prameyam dvimūlayogaḥ 100000 11 99989 siddham |'
    "$out_bin" "$w_deva" > "$tmpd/nat_d.txt"
    "$out_bin" "$w_iast" > "$tmpd/nat_i.txt"
    cat "$tmpd/c13_b.hny" > "$tmpd/ref.hny"
    printf '\nask bytes(hsx_compile_bundle("%s"))\n' "$w_deva" >> "$tmpd/ref.hny"
    "$HNY" run "$tmpd/ref.hny" --bytes > "$tmpd/hny_d.txt"
    cmp -s "$tmpd/nat_d.txt" "$tmpd/hny_d.txt" || die "build-witness: native output != hny!"
    cmp -s "$tmpd/nat_d.txt" "$tmpd/nat_i.txt" || die "build-witness: native Deva != IAST!"
    printf 'WITNESS_SELF_HOST_OK: bin=%s parity_hny=1 deva_eq_iast=1 sha256=%s\n' "$out_bin" "$(sha256sum "$tmpd/nat_d.txt" | awk '{print $1}')"
  fi
}

cmd_build_graphify() {
  local out_bin="$ROOT/out/hsc_graphify.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-graphify: unknown option $1" ;;
    esac
  done
  local prog="$ROOT/progs/graphify.hny"
  [[ -f "$prog" ]] || die "missing pure-HoneySpeak Graphify source: $prog"
  cmd_compile "$prog" -o "$out_bin"
  if (( verify == 1 )); then
    local tmpd
    tmpd="$(make_tmpd hsc_bgf)"
    local g_nat g_awk
    g_nat="$(HSC_GRAPHIFY_ENGINE=native HSC_GRAPHIFY_BIN="$out_bin" "$ROOT/build_graphify.sh" "$tmpd/nat.json")"
    g_awk="$(HSC_GRAPHIFY_ENGINE=awk "$ROOT/build_graphify.sh" "$tmpd/awk.json")"
    local sha_nat sha_awk
    sha_nat="$(jq -c . "$tmpd/nat.json" | sha256sum | awk '{print $1}')"
    sha_awk="$(jq -c . "$tmpd/awk.json" | sha256sum | awk '{print $1}')"
    [[ "$sha_nat" == "$sha_awk" ]] || die "build-graphify: canonical jq SHA-256 mismatch ($sha_nat != $sha_awk)!"
    printf 'GRAPHIFY_SELF_HOST_OK: bin=%s canonical_sha256_match_awk=1 sha256=%s info=(%s)\n' "$out_bin" "$sha_nat" "$g_nat"
  fi
}

cmd_build_auditor() {
  local out_bin="$ROOT/out/hsc_audit_stepping.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-auditor: unknown option $1" ;;
    esac
  done
  local prog="$ROOT/progs/audit_stepping.hny"
  [[ -f "$prog" ]] || die "missing pure-HoneySpeak stepping auditor source: $prog"
  cmd_compile "$prog" -o "$out_bin"
  if (( verify == 1 )); then
    local out_nat out_awk
    out_nat="$(HSC_AUDIT_ENGINE=native HSC_AUDIT_BIN="$out_bin" "$ROOT/audit_stepping.sh" --strict --c7-check "$ROOT/src" "$prog")"
    out_awk="$(HSC_AUDIT_ENGINE=awk "$ROOT/audit_stepping.sh" --strict --c7-check "$ROOT/src" "$prog")"
    [[ "$out_nat" == "$out_awk" ]] || die "build-auditor: native output differs from reference AWK!"
    grep -q 'unlabelled_until=0 c7_verified=1 status=CLEAN' <<< "$out_nat" || die "build-auditor: unexpected status: $out_nat"
    printf 'AUDITOR_SELF_HOST_OK: bin=%s parity_awk=1 summary=(%s)\n' "$out_bin" "$(printf '%s\n' "$out_nat" | tail -n 1)"
  fi
}

cmd_build_compiler() {
  local stage0=0 verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --stage0) stage0=1; shift ;;
      --verify) verify=1; shift ;;
      *) die "build-compiler: unknown option $1" ;;
    esac
  done
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_runtime_talk.hny"
  require_lib "$ROOT/src/hsc_epistemic_native.hny"
  require_lib "$ROOT/src/hsc_native_x86.hny"
  local cli="$ROOT/progs/hsc_compile_cli.hny"
  [[ -f "$cli" ]] || die "missing pure-HoneySpeak single-source compiler driver: $cli"

  local tmpd
  tmpd="$(make_tmpd hsc_bcmp)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" "$cli" > "$tmpd/ss_raw.hny"
  run_treeshake_fast "$tmpd/ss_raw.hny" 'hcc_main' "$tmpd/ss_prog.hny" "$tmpd/ss.st"
  sed -i '/^ask /d' "$tmpd/ss_prog.hny"
  grep -E '^ask ' "$cli" >> "$tmpd/ss_prog.hny"

  mkdir -p "$ROOT/out"
  local s1="$ROOT/out/hsc_compile_s1.elf"
  local s2="$ROOT/out/hsc_compile_s2.elf"
  local s3="$ROOT/out/hsc_compile_s3.elf"
  local final="$ROOT/out/hsc_compile.elf"
  local seed_bin=""

  if (( stage0 == 1 )) || [[ ! -x "$s1" && ! -x "$final" ]]; then
    HSC_COMPILE_ENGINE=hny cmd_compile "$tmpd/ss_prog.hny" --allow-until -o "$s1"
    seed_bin="$s1"
  elif [[ -x "$final" ]]; then
    seed_bin="$final"
  else
    seed_bin="$s1"
  fi

  local t0 t1 t2 t3 m1 m2 m3
  t0="$(date +%s%3N)"
  if [[ "$seed_bin" != "$s1" ]]; then
    m1="$("$seed_bin" "$tmpd/ss_prog.hny" "$s1" 1)"
    chmod +x "$s1"
    grep -q '^COMPILE_OK ' <<< "$m1" || die "build-compiler: S0->S1 failed: $m1"
  fi
  t1="$(date +%s%3N)"
  m2="$("$s1" "$tmpd/ss_prog.hny" "$s2" 1)"
  t2="$(date +%s%3N)"
  chmod +x "$s2"
  grep -q '^COMPILE_OK ' <<< "$m2" || die "build-compiler: S1->S2 failed: $m2"

  m3="$("$s2" "$tmpd/ss_prog.hny" "$s3" 1)"
  t3="$(date +%s%3N)"
  chmod +x "$s3"
  grep -q '^COMPILE_OK ' <<< "$m3" || die "build-compiler: S2->S3 failed: $m3"

  local sha2 sha3 sz2
  sha2="$(sha256sum "$s2" | awk '{print $1}')"
  sha3="$(sha256sum "$s3" | awk '{print $1}')"
  sz2="$(stat -c '%s' "$s2")"
  [[ "$sha2" == "$sha3" ]] || die "build-compiler: FIXED POINT BROKEN ($sha2 != $sha3)"

  cp -f "$s2" "$final"
  chmod +x "$final"
  printf 'BUILD_COMPILER_OK: out=%s bytes=%s sha256=%s s1_s2_ms=%s s2_s3_ms=%s single_source=1 fixed_point=1\n' \
    "$final" "$sz2" "$sha2" "$((t2 - t1))" "$((t3 - t2))"

  if (( verify == 1 )); then
    "$ROOT/tests/verify_bootstrap.sh"
  fi
}

cmd_compile_sanskrit() {
  local target="sandhi" out_elf="" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --target|-t) target="${2:?missing target}"; shift 2 ;;
      -o|--out)    out_elf="${2:?missing path}"; shift 2 ;;
      --verify)    verify=1; shift ;;
      *) die "compile-sanskrit: unknown option $1" ;;
    esac
  done
  [[ -n "$out_elf" ]] || die "usage: honeyspeakc.sh compile-sanskrit --target <sandhi|meter|rupa|word|digest|wav|export|esfr> -o <out.elf> [--verify]"
  local hs_root="${HONEYSPEAK_ROOT:-/home/kingchipo/AGDEV/honeyspeak}"
  [[ -f "$hs_root/src/unified/core.hny" ]] || die "missing HoneySpeak core.hny under $hs_root"
  local tmpd
  tmpd="$(make_tmpd hsc_sanskrit)"
  build_hs46_bundle() {
    local dst="$1" ln
    : > "$dst"
    while IFS= read -r ln; do
      ln="${ln%$'\r'}"
      [[ -z "$ln" || "$ln" == \#* ]] && continue
      [[ -f "$hs_root/$ln" ]] && { cat "$hs_root/$ln" >> "$dst"; printf '\n' >> "$dst"; }
    done < "$hs_root/libs.list"
  }
  case "$target" in
    sandhi)
      local entry='text([todeva(jn(fromany(arg_str(1)), fromany(arg_str(2)), 1)), text(9), toiast(jn(fromany(arg_str(1)), fromany(arg_str(2)), 1))])'
      run_treeshake_fast "$hs_root/src/unified/core.hny" "$entry" "$tmpd/prog.hny" "$tmpd/prog.st"
      cmd_compile "$tmpd/prog.hny" -o "$out_elf"
      if (( verify == 1 )); then
        local od oi
        od="$("$out_elf" "इति" "अपि")"
        oi="$("$out_elf" "iti" "api")"
        [[ "$od" == "$oi" && "$od" == $'इत्यपि\tityapi' ]] || die "compile-sanskrit sandhi verify failed: ($od) vs ($oi)"
        local od2 oi2
        od2="$("$out_elf" "महा" "ईशः")"
        oi2="$("$out_elf" "mahā" "īśaḥ")"
        [[ "$od2" == "$oi2" && "$od2" == $'महेशः\tmaheśaḥ' ]] || die "compile-sanskrit sandhi verify #2 failed: ($od2)"
        local od3
        od3="$("$out_elf" "रामः" "गच्छति")"
        [[ "$od3" == $'रामो गच्छति\trāmo gacchati' ]] || die "compile-sanskrit sandhi verify #3 failed: ($od3)"
        local wrc=0
        "$out_elf" "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" "a" >/dev/null 2>&1 || wrc=$?
        [[ "$wrc" -eq 3 ]] || die "compile-sanskrit chk64 wall failed (rc=$wrc)"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=sandhi deva_eq_iast=1 chk64_wall=3 sample=%s\n' "$od"
      fi
      ;;
    meter)
      cat "$hs_root/src/unified/core.hny" "$hs_root/src/unified/native_sound_agent.hny" "$hs_root/src/unified/snd_pcm_dict.hny" > "$tmpd/mb.hny"
      local entry='[sd_anustubh_count(arg_str(1)), sd_anustubh_ok(arg_str(1)), sd_anustubh_wall(arg_str(1)), nsa_chandas_pattern(arg_str(1))]'
      run_treeshake_fast "$tmpd/mb.hny" "$entry" "$tmpd/prog.hny" "$tmpd/prog.st"
      cmd_compile "$tmpd/prog.hny" --allow-until -o "$out_elf"
      if (( verify == 1 )); then
        local md mi mb
        md="$("$out_elf" "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः")"
        mi="$("$out_elf" "dharmakṣetre kurukṣetre samavetā yuyutsavaḥ")"
        mb="$("$out_elf" "धर्मक्षेत्रे कुरुक्षेत्रे")"
        [[ "$md" == "$mi" && "$md" == "[16, 1, 0, GGGGLGGGLLGGLGLG]" && "$mb" == "[8, 0, 1, GGGGLGGG]" ]] || die "compile-sanskrit meter verify failed: ($md) / ($mb)"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=meter deva_eq_iast=1 bg1_1=%s fault=%s\n' "$md" "$mb"
      fi
      ;;
    rupa)
      [[ -f "$hs_root/src/unified/rupa_engine.hny" ]] || die "missing HoneySpeak rupa_engine.hny under $hs_root"
      cat "$hs_root/src/unified/core.hny" "$hs_root/src/unified/rupa_engine.hny" > "$tmpd/rb.hny"
      local entry='[todeva(lat(fromany(arg_str(1)), 0)), toiast(lat(fromany(arg_str(1)), 0)), todeva(noun(fromany(arg_str(2)), 0)), toiast(noun(fromany(arg_str(2)), 0)), todeva(form(fromany(arg_str(3)), 1, 0, 0)), toiast(form(fromany(arg_str(3)), 1, 0, 0)), todeva(passive(fromany(arg_str(1)), 0, 0)), toiast(passive(fromany(arg_str(1)), 0, 0))]'
      run_treeshake_fast "$tmpd/rb.hny" "$entry" "$tmpd/prog.hny" "$tmpd/prog.st"
      cmd_compile "$tmpd/prog.hny" --allow-until -o "$out_elf"
      if (( verify == 1 )); then
        local rd ri
        rd="$("$out_elf" "भू" "देव" "भू")"
        ri="$("$out_elf" "bhū" "deva" "bhū")"
        [[ "$rd" == "$ri" && "$rd" == "[भवति, bhavati, देवः, devaḥ, भवति, bhavati, भूयते, bhūyate]" ]] || die "compile-sanskrit rupa verify failed: ($rd) vs ($ri)"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=rupa deva_eq_iast=1 sample=%s\n' "$rd"
      fi
      ;;
    word)
      build_hs46_bundle "$tmpd/hs46.hny"
      local entry='bytes(text([paricaya_any(arg_str(1)), text(10)]))'
      run_treeshake_fast "$tmpd/hs46.hny" "$entry" "$tmpd/prog.hny" "$tmpd/prog.st"
      cmd_compile "$tmpd/prog.hny" --allow-until -o "$out_elf"
      if (( verify == 1 )); then
        "$out_elf" "गच्छति" > "$tmpd/w_deva.out"
        "$out_elf" "gacchati" > "$tmpd/w_iast.out"
        "$hs_root/honeyspeak.sh" word "गच्छति" > "$tmpd/w_ref.out"
        cmp -s "$tmpd/w_deva.out" "$tmpd/w_ref.out" || die "compile-sanskrit word verify Deva != honeyspeak.sh word"
        cmp -s "$tmpd/w_deva.out" "$tmpd/w_iast.out" || die "compile-sanskrit word verify Deva != IAST"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=word deva_eq_iast=1 sha256=%s\n' "$(sha256sum "$tmpd/w_deva.out" | awk '{print $1}')"
      fi
      ;;
    digest)
      [[ -f "$hs_root/src/unified/native_sound_agent.hny" ]] || die "missing HoneySpeak native_sound_agent.hny under $hs_root"
      cat "$hs_root/src/unified/core.hny" "$hs_root/src/unified/native_sound_agent.hny" > "$tmpd/db.hny"
      local entry='[nsa_msg_digest_hex(arg_str(1)), nsa_msg_digest_hex(arg_str(2)), nsa_msg_agree(arg_str(1), arg_str(2)), nsa_msg_agree(arg_str(1), "अन्यत्")]'
      run_treeshake_fast "$tmpd/db.hny" "$entry" "$tmpd/prog.hny" "$tmpd/prog.st"
      cmd_compile "$tmpd/prog.hny" --allow-until -o "$out_elf"
      if (( verify == 1 )); then
        local out_nat out_hny
        out_nat="$("$out_elf" "धर्मक्षेत्रे कुरुक्षेत्रे" "dharmakṣetre kurukṣetre")"
        cat "$tmpd/db.hny" > "$tmpd/ref.hny"
        printf '\nask bytes(text(["[", nsa_msg_digest_hex("धर्मक्षेत्रे कुरुक्षेत्रे"), ", ", nsa_msg_digest_hex("dharmakṣetre kurukṣetre"), ", ", text(nsa_msg_agree("धर्मक्षेत्रे कुरुक्षेत्रे", "dharmakṣetre kurukṣetre"), 10), ", ", text(nsa_msg_agree("धर्मक्षेत्रे कुरुक्षेत्रे", "अन्यत्"), 10), "]"]))\n' >> "$tmpd/ref.hny"
        out_hny="$("$HNY" run "$tmpd/ref.hny" --bytes | tr -d '\r\n')"
        [[ "$out_nat" == "$out_hny" ]] || die "compile-sanskrit digest verify failed: nat=($out_nat) vs hny=($out_hny)"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=digest bit_exact_hny=1 agree=1 sample=%s\n' "$out_nat"
      fi
      ;;
    wav)
      [[ -f "$hs_root/src/unified/snd_pcm_dict.hny" ]] || die "missing HoneySpeak snd_pcm_dict.hny under $hs_root"
      local w_entry='sd_wheel(0, 20)'
      run_treeshake_fast "$hs_root/src/unified/snd_pcm_dict.hny" "$w_entry" "$tmpd/wheel_min.hny" "$tmpd/wheel_min.st"
      LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$tmpd/wheel_min.hny" > "$tmpd/prog.hny"
      cat >> "$tmpd/prog.hny" <<'WAV_EOF'
push_le2(bc, v) = bcat_byte(bcat_byte(bc, v mod 256), (v div 256) mod 256)
push_le4(bc, v) = push_le2(push_le2(bc, v mod 65536), (v div 65536) mod 65536)
emit_hdr(bc, n, rate) = push_le4(bcat_push(push_le2(push_le2(push_le4(push_le4(push_le2(push_le2(push_le4(bcat_push(push_le4(bcat_push(bc, "RIFF", 0, 4), 36 + 2 * n), "WAVEfmt ", 0, 8), 16), 1), 1), rate), 2 * rate), 2), 16), "data", 0, 4), 2 * n)
samp(i, p1, p2) = ((sd_wheel(i, p1) + sd_wheel(i, p2)) div 2) mod 65536
wav_s(bc, i, n, p1, p2) = [push_le2(bc, samp(i, p1, p2)), i + 1, n, p1, p2]
wav_d(bc, i, n, p1, p2) = i >= n
-- choice synth_wav: bounded N-sample PCM audio loop
synth_wav(n, rate, p1, p2) = until(wav_s(emit_hdr(bcat_new(44 + 2 * n + 16), n, rate), 0, n, p1, p2), wav_d) at 0
ask write_file(arg_str(1), synth_wav(arg(2), arg(3), arg(4), arg(5)))
ask [sd_wheel(0, 20), sd_wheel(1, 20), sd_wheel(5, 20), sd_wheel(10, 20)]
WAV_EOF
      cmd_compile "$tmpd/prog.hny" -o "$out_elf"
      if (( verify == 1 )); then
        local wout wsz wriff wwave
        wout="$("$out_elf" "$tmpd/tone.wav" 4000 8000 20 30)"
        wsz="$(stat -c '%s' "$tmpd/tone.wav")"
        wriff="$(dd if="$tmpd/tone.wav" bs=1 count=4 2>/dev/null)"
        wwave="$(dd if="$tmpd/tone.wav" bs=1 skip=8 count=4 2>/dev/null)"
        [[ "$wsz" -eq 8044 && "$wriff" == "RIFF" && "$wwave" == "WAVE" ]] || die "compile-sanskrit wav verify failed: sz=$wsz riff=$wriff wave=$wwave"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=wav bytes=%s header=%s%s wheel=%s\n' "$wsz" "$wriff" "$wwave" "$(printf '%s' "$wout" | tail -n 1)"
      fi
      ;;
    export)
      build_hs46_bundle "$tmpd/hs46.hny"
      local entry='bytes(we_export_word(arg_str(1), sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_inst_sanskrit(sg_add_prim(sg_empty, sg_prim_sanskrit("गोलः", "सुवर्णेन", 14, 14, 14)), 0, "काचेन", 28, 18, 0), "न्यासः", 0, 0 - 1, 0 - 16, 18, 0), "सन्धिः", 1, 2, 6, 0, 0), 3, cm_lens_preset("चित्रपटः", [0, 38, 0 - 104], [6, 18, 0]), [120, 190, 0 - 110], [255, 244, 224], [1, 36, 40, 0 - 30, 255, 190, 110, 220], 0))'
      run_treeshake_fast "$tmpd/hs46.hny" "$entry" "$tmpd/prog.hny" "$tmpd/prog.st"
      cmd_compile "$tmpd/prog.hny" --allow-until -o "$out_elf"
      if (( verify == 1 )); then
        "$out_elf" "जालचित्रम्" > "$tmpd/nat.wgsl"
        "$out_elf" "तेजःसूत्रम्" > "$tmpd/nat.glsl"
        "$out_elf" "विश्वलेखः" > "$tmpd/nat.usda"
        "$hs_root/honeyspeak.sh" export wgsl "$tmpd/ref.wgsl" >/dev/null
        "$hs_root/honeyspeak.sh" export glsl "$tmpd/ref.glsl" >/dev/null
        "$hs_root/honeyspeak.sh" export usda "$tmpd/ref.usda" >/dev/null
        cmp -s "$tmpd/nat.wgsl" "$tmpd/ref.wgsl" || die "compile-sanskrit export WGSL mismatch"
        cmp -s "$tmpd/nat.glsl" "$tmpd/ref.glsl" || die "compile-sanskrit export GLSL mismatch"
        cmp -s "$tmpd/nat.usda" "$tmpd/ref.usda" || die "compile-sanskrit export USDA mismatch"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=export wgsl=%s glsl=%s usda=%s bit_exact_hny=1\n' \
          "$(stat -c '%s' "$tmpd/nat.wgsl")" "$(stat -c '%s' "$tmpd/nat.glsl")" "$(stat -c '%s' "$tmpd/nat.usda")"
      fi
      ;;
    esfr)
      build_hs46_bundle "$tmpd/hs46.hny"
      local entry='bytes(ef_emit_esfr_wgsl(sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_inst_sanskrit(sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_prim(sg_add_op_sanskrit(sg_add_prim(sg_add_prim(sg_empty, sg_prim_sanskrit("तलम्", "शिलया", 0, 0, 0)), sg_prim_sanskrit("कङ्कणम्", "सुवर्णेन", 16, 5, 14)), "न्यासः", 1, 0, 0 - 18, 18, 0), sg_prim_sanskrit("गोलः", "रजतेन", 12, 0, 0)), "न्यासः", 3, 0, 20, 14, 0), "सन्धिः", 2, 4, 8, 0, 0), 3, "काचेन", 0, 26, 70), "योगः", 0, 5, 0, 0, 0), "योगः", 7, 6, 0, 0, 0), 8, cm_lens_preset("मध्यमः", [0, 26, 0 - 108], [0, 26, 0]), [120, 190, 0 - 110], [255, 244, 224], [1, 36, 42, 0 - 30, 255, 190, 110, 220], 0))'
      run_treeshake_fast "$tmpd/hs46.hny" "$entry" "$tmpd/prog.hny" "$tmpd/prog.st"
      cmd_compile "$tmpd/prog.hny" --allow-until -o "$out_elf"
      if (( verify == 1 )); then
        "$out_elf" > "$tmpd/nat_esfr.wgsl"
        "$hs_root/honeyspeak.sh" esfr "$tmpd/ref_esfr.wgsl" >/dev/null
        cmp -s "$tmpd/nat_esfr.wgsl" "$tmpd/ref_esfr.wgsl" || die "compile-sanskrit esfr 4D-ESFR WGSL mismatch"
        printf 'COMPILE_SANSKRIT_VERIFY_OK: target=esfr bytes=%s sha256=%s bit_exact_hny=1\n' \
          "$(stat -c '%s' "$tmpd/nat_esfr.wgsl")" "$(sha256sum "$tmpd/nat_esfr.wgsl" | awk '{print $1}')"
      fi
      ;;
    *) die "compile-sanskrit: unknown target $target (use sandhi|meter|rupa|word|digest|wav|export|esfr)" ;;
  esac
}

cmd_version() {
  require_hny
  local nlibs
  nlibs="$(grep -cvE '^[[:space:]]*(#|$)' "$ROOT/libs.list" 2>/dev/null || echo 15)"
  printf 'HoneySpeakC %s (मधुवाक्संकलकः — %s pure HoneySpeak layers C1-C%s, 0 Rust/C/Python)\n' "$HSC_VER" "$nlibs" "$nlibs"
  "$HNY" version
}

# Encode an arbitrary multi-line UTF-8 source file safely as a 1-line Honey V1 `text([...])` literal.
encode_file_as_hny_text() {
  local fpath="$1"
  LC_ALL=C awk '
    BEGIN { printf "text([" ; first = 1 }
    {
      sub(/\r$/, "")
      if (NR > 1) {
        if (!first) printf ", "
        printf "HSI_NL"
        first = 0
      }
      n = split($0, parts, "\"")
      for (i = 1; i <= n; i++) {
        if (i > 1) {
          if (!first) printf ", "
          printf "HSI_DQ"
          first = 0
        }
        if (length(parts[i]) > 0) {
          if (!first) printf ", "
          printf "\"%s\"", parts[i]
          first = 0
        }
      }
    }
    END {
      if (first) printf "\"\""
      printf "])\n"
    }
  ' "$fpath"
}

cmd_compile() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_runtime_talk.hny"
  require_lib "$ROOT/src/hsc_epistemic_native.hny"
  require_lib "$ROOT/src/hsc_native_x86.hny"

  local src_arg="" out_elf="" verify=0 do_run=0 allow_until=0 no_desugar=0 do_resolve=0 talk_mode=0 prim_kb=1024
  local -a lib_args=()
  local -a run_args=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out)      out_elf="${2:?missing path after $1}"; shift 2 ;;
      --verify)      verify=1; shift ;;
      --run)         do_run=1; shift ;;
      --allow-until) allow_until=1; shift ;;
      --no-desugar)  no_desugar=1; shift ;;
      --resolve)     do_resolve=1; shift ;;
      --lib-dir|-I)  lib_args+=(--lib-dir "${2:?missing dir after $1}"); shift 2 ;;
      --talk)        talk_mode=1; shift ;;
      --prim-kb)     prim_kb="${2:?missing KB after $1}"; shift 2 ;;
      --)            shift; run_args=("$@"); break ;;
      -*)            die "compile: unknown option $1" ;;
      *)
        if [[ -z "$src_arg" ]]; then src_arg="$1"; else die "compile: unexpected arg: $1"; fi
        shift
        ;;
    esac
  done
  [[ -n "$src_arg" ]] || die "usage: honeyspeakc.sh compile <file.hny_or_source> -o <out.elf> [--resolve] [--lib-dir <dir>]... [--talk] [--prim-kb N] [--allow-until] [--no-desugar] [--verify] [--run] [-- args...]"

  local tmpd
  tmpd="$(make_tmpd hsc_compile)"
  local src_file="$tmpd/input.hny"
  local disp_name="$src_arg"
  local is_real_file=0
  if [[ -f "$src_arg" ]]; then
    cp -- "$src_arg" "$src_file"
    is_real_file=1
  else
    printf '%s\n' "$src_arg" > "$src_file"
    disp_name="<inline>"
  fi
  if [[ -z "$out_elf" ]]; then
    out_elf="$tmpd/a.out"
  fi

  # Auto-desugar / recursive module resolution (`C16` `out/hsc_desugar.elf`)
  local desug_bin="${HSC_DESUGAR_BIN:-$ROOT/out/hsc_desugar.elf}"
  local compile_src="$src_file"
  if (( do_resolve == 1 )); then
    [[ -x "$desug_bin" ]] || cmd_build_desugar >/dev/null
    local res_in="$src_file"
    (( is_real_file == 1 )) && res_in="$src_arg"
    local -a rcmd=("$desug_bin" --resolve "$res_in")
    (( ${#lib_args[@]} > 0 )) && rcmd+=("${lib_args[@]}")
    rcmd+=(-o "$tmpd/desugared.hny")
    if "${rcmd[@]}" >/dev/null 2>"$tmpd/desug.err"; then
      compile_src="$tmpd/desugared.hny"
    else
      cat "$tmpd/desug.err" >&2 || true
      "${rcmd[@]}" >&2 || true
      die "compile: C16 --resolve refused program ($disp_name)"
    fi
  elif (( no_desugar == 0 )) && [[ -x "$desug_bin" ]]; then
    if grep -qE '(स्थापय|sthāpaya|\blet[[:space:]]+|उपयोगः|upayogaḥ|^[[:space:]]*use[[:space:]]+")' "$src_file"; then
      if "$desug_bin" --desugar "$src_file" "$tmpd/desugared.hny" >/dev/null 2>"$tmpd/desug.err"; then
        compile_src="$tmpd/desugared.hny"
      else
        "$desug_bin" --diag "$src_file" "$disp_name" >&2 || true
        die "compile: C16 desugar refused program ($disp_name)"
      fi
    fi
  fi

  if (( talk_mode == 1 )); then
    local tcbin="${HSC_TALK_COMPILE_BIN:-$ROOT/out/hsc_talk_compile.elf}"
    [[ -x "$tcbin" ]] || cmd_build_talk_compiler >/dev/null
    mkdir -p "$(dirname "$out_elf")"
    local tc_out
    if ! tc_out="$("$tcbin" "$compile_src" "$out_elf" "$allow_until" "$prim_kb" 1 2>&1)"; then
      rm -f "$out_elf"
      die "compile --talk: REFUSED program ($disp_name): $tc_out"
    fi
    chmod +x "$out_elf"
    local sha sz_v
    sz_v="$(wc -c < "$out_elf" | tr -d ' ')"
    sha="$(sha256sum "$out_elf" | awk '{print $1}')"
    printf 'COMPILE_TALK_ELF_OK: out=%s bytes=%s sha256=%s prim_kb=%s (%s)\n' "$out_elf" "$sz_v" "$sha" "$prim_kb" "$(tr -d '\r\n' <<< "$tc_out")"
    return 0
  fi

  local engine="${HSC_COMPILE_ENGINE:-auto}"
  local nat_bin="${HSC_COMPILE_BIN:-$ROOT/out/hsc_compile.elf}"
  local use_native=0
  if [[ "$engine" == "native" ]]; then
    [[ -x "$nat_bin" ]] || die "compile: HSC_COMPILE_ENGINE=native requested, but $nat_bin is missing (run build-compiler)"
    use_native=1
  elif [[ "$engine" != "hny" && -x "$nat_bin" ]]; then
    # v0.8.0 self-hosted native compiler supports ALL 47 HNY64 routines (including Tag-3 ratio/quotients/convergents/digest/holding/after/holding_jump/read/total, 0-arg memoization, and dynamic growable SYS_mmap heap) — ZERO ~/bin/hny fallback!
    use_native=1
  fi

  mkdir -p "$(dirname "$out_elf")"
  local used_engine="hny"
  local sz_v=0
  if (( use_native == 1 )); then
    used_engine="native"
    if ! "$nat_bin" "$compile_src" "$out_elf" "$allow_until" >"$tmpd/nat_c.out" 2>"$tmpd/nat_c.err"; then
      rm -f "$out_elf"
      if [[ -x "$desug_bin" ]]; then
        "$desug_bin" --diag "$src_file" "$disp_name" >&2 || true
      fi
      local emsg
      emsg="$(tr -d '\r\n' < "$tmpd/nat_c.err")"
      [[ -n "$emsg" ]] || emsg="$(tr -d '\r\n' < "$tmpd/nat_c.out")"
      die "compile: REFUSED program (engine=native ${emsg:-err}; 1=syntax 2=stepping 3=dup-fn 4=no-asks 6=undef-fn 7=arity 8=undef-var 9=bad-node)"
    fi
    sz_v="$(wc -c < "$out_elf" | tr -d ' ')"
    (( sz_v > 0 )) || { rm -f "$out_elf"; die "compile: native compiler emitted empty ELF"; }
  else
    local encoded_expr
    encoded_expr="$(encode_file_as_hny_text "$compile_src")"

    cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" > "$tmpd/emit.hny"
    {
      printf '\nhsc_c_src = %s\n' "$encoded_expr"
      printf 'hsc_c_res = hsb_compile_src_ex(hsc_c_src, %s)\n' "$allow_until"
      printf 'hsc_c_elf = hsb_compile_elf(hsc_c_res)\n'
      local ck
      for ck in $(seq 0 47); do
        printf 'ask bytes(hsb_chunk_val(hsc_c_elf, %d), hsb_chunk_len(hsc_c_elf, %d))\n' "$ck" "$ck"
      done
    } >> "$tmpd/emit.hny"

    if ! "$HNY" run "$tmpd/emit.hny" --bytes > "$out_elf" 2>"$tmpd/emit.err"; then
      cat "$tmpd/emit.err" >&2
      rm -f "$out_elf"
      die "compile: HoneySpeakC compiler execution failed"
    fi

    sz_v="$(wc -c < "$out_elf" | tr -d ' ')"
    if (( sz_v == 0 )); then
      rm -f "$out_elf"
      cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" > "$tmpd/chk.hny"
      printf '\nhsc_c_src = %s\nhsc_c_res = hsb_compile_src_ex(hsc_c_src, %s)\nask [hsb_compile_ok(hsc_c_res), hsb_compile_err(hsc_c_res), hsi_len(hsb_compile_elf(hsc_c_res))]\n' "$encoded_expr" "$allow_until" >> "$tmpd/chk.hny"
      local status_line ok_v err_v
      status_line="$("$HNY" run "$tmpd/chk.hny" --values 2>"$tmpd/chk.err")" || {
        cat "$tmpd/chk.err" >&2
        die "compile: HoneySpeakC compiler execution failed"
      }
      read -r ok_v err_v _ <<< "$(printf '%s' "$status_line" | tr -d '[],' )"
      die "compile: REFUSED program (engine=hny ok=${ok_v:-0} err=${err_v:-1}; 1=parse/stepping 2=undef-fn 3=arity 4=undef-var 5=bad-node)"
    fi
  fi
  chmod +x "$out_elf"

  local sha
  sha="$(sha256sum "$out_elf" | awk '{print $1}')"
  printf 'COMPILE_ELF_OK: out=%s bytes=%s sha256=%s engine=%s\n' "$out_elf" "$sz_v" "$sha" "$used_engine"

  if (( verify == 1 )); then
    local t0 t1 t2 t3 nat_ms hny_ms
    t0="$(date +%s%3N)"
    "$out_elf" "${run_args[@]}" > "$tmpd/nat.out"
    t1="$(date +%s%3N)"
    nat_ms=$((t1 - t0))

    t2="$(date +%s%3N)"
    if "$HNY" run "$src_file" --values > "$tmpd/hny.out" 2>"$tmpd/hny.err"; then
      t3="$(date +%s%3N)"
      hny_ms=$((t3 - t2))
      if ! cmp -s "$tmpd/nat.out" "$tmpd/hny.out"; then
        echo "COMPILE_VERIFY_FAIL: native stdout differs from hny --values!" >&2
        diff -u "$tmpd/hny.out" "$tmpd/nat.out" >&2 || true
        exit 1
      fi
      printf 'COMPILE_VERIFY_OK: bit_exact=1 native_ms=%s hny_ms=%s lines=%s\n' "$nat_ms" "$hny_ms" "$(wc -l < "$tmpd/nat.out" | tr -d ' ')"
    else
      printf 'COMPILE_VERIFY_NATIVE_OK: executed=1 native_ms=%s lines=%s (native-only syntax/recursion/intrinsics)\n' "$nat_ms" "$(wc -l < "$tmpd/nat.out" | tr -d ' ')"
    fi
  fi

  if (( do_run == 1 )); then
    "$out_elf" "${run_args[@]}"
  fi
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
  run_treeshake_fast "$bundle" "$entry_expr" "$out_file" "$stats_file"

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

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    if [[ -n "$out" ]]; then
      mkdir -p "$(dirname "$out")"
      "$sbin" jump "$kind" "$w" "$h" "$m" "$ticks" "$c0" "$cr" "$cl" "$bias" "$seed" > "$out"
    else
      "$sbin" jump "$kind" "$w" "$h" "$m" "$ticks" "$c0" "$cr" "$cl" "$bias" "$seed"
    fi
    return 0
  fi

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

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    if [[ -n "$out" ]]; then
      mkdir -p "$(dirname "$out")"
      "$sbin" spirv "$kind" "$w" "$h" "$m" "$ticks" "$c0" "$cr" "$cl" "$bias" "$seed" > "$out"
    else
      "$sbin" spirv "$kind" "$w" "$h" "$m" "$ticks" "$c0" "$cr" "$cl" "$bias" "$seed"
    fi
    return 0
  fi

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

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    mkdir -p "$(dirname "$out")"
    "$sbin" elf-x86 "$m" "$ticks" "$c0" "$bias" "$seed" > "$out"
    chmod +x "$out"
    return 0
  fi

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

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    mkdir -p "$(dirname "$out")"
    "$sbin" elf-avx2 "$c0" "$bias" "${larr[0]}" "${larr[1]}" "${larr[2]}" "${larr[3]}" "${larr[4]}" "${larr[5]}" "${larr[6]}" "${larr[7]}" > "$out"
    chmod +x "$out"
    return 0
  fi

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

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    mkdir -p "$(dirname "$out")"
    "$sbin" elf-riscv "$w" "$m" "$c0" "$bias" "$seed" > "$out"
    chmod +x "$out"
    return 0
  fi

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

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    if [[ -n "$out" ]]; then
      mkdir -p "$(dirname "$out")"
      "$sbin" netlist "$summary" "$kind" "$w" "$h" "$m" "$ticks" "$c0" "$cr" "$cl" "$bias" "$seed" > "$out"
    else
      "$sbin" netlist "$summary" "$kind" "$w" "$h" "$m" "$ticks" "$c0" "$cr" "$cl" "$bias" "$seed"
    fi
    return 0
  fi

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

cmd_compile_witness() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_parser.hny"
  require_lib "$ROOT/src/hsc_witness_compiler.hny"

  local src_arg="" out_hny="" emit_hsk="" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out)     out_hny="${2:?missing path after $1}"; shift 2 ;;
      --emit-hsk)   emit_hsk="${2:?missing path after $1}"; shift 2 ;;
      --verify)     verify=1; shift ;;
      -*)           die "compile-witness: unknown option $1" ;;
      *)
        if [[ -z "$src_arg" ]]; then
          src_arg="$1"
        else
          die "compile-witness: unexpected positional arg: $1"
        fi
        shift
        ;;
    esac
  done
  [[ -n "$src_arg" ]] || die "usage: honeyspeakc.sh compile-witness <hsk_str_or_file> [-o out.hny] [--emit-hsk out.hsk] [--verify]"

  local src="$src_arg"
  if [[ -f "$src_arg" ]]; then
    src="$(LC_ALL=C awk '
      {
        sub(/\r$/, "", $0)
        line = $0
        sub(/^[ \t]+/, "", line)
        sub(/[ \t]+$/, "", line)
        if (line == "" || line ~ /^--/ || line ~ /^#/) next
        print line
        exit
      }
    ' "$src_arg")"
    [[ -n "$src" ]] || die "compile-witness: no witness statement found in file: $src_arg"
  fi

  if [[ "$src" == *\"* || "$src" == *$'\n'* ]]; then
    die "compile-witness: witness statement must not contain double quotes or newlines"
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_wit)"

  # Fast self-hosted native C13 witness compiler (`out/hsc_witness.elf`, ~5x faster than ~/bin/hny, 100% SHA-256 identical).
  # Falls back cleanly to C1 + C7 + C13 under ~/bin/hny during bootstrap or when `HSC_WITNESS_ENGINE=hny`.
  local wit_bin="${HSC_WITNESS_BIN:-$ROOT/out/hsc_witness.elf}"
  if [[ "${HSC_WITNESS_ENGINE:-auto}" != "hny" && -x "$wit_bin" ]]; then
    "$wit_bin" "$src" > "$tmpd/bundle.txt" 2>"$tmpd/run.err" || {
      cat "$tmpd/run.err" >&2
      die "compile-witness: native witness compiler execution failed"
    }
  else
    # Minimal C1 + C7 + C13 compile stack under ~/bin/hny (zero dependency on C2..C6/C8..C12!)
    cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_parser.hny" "$ROOT/src/hsc_witness_compiler.hny" > "$tmpd/prog.hny"
    printf '\nask bytes(hsx_compile_bundle("%s"))\n' "$src" >> "$tmpd/prog.hny"

    "$HNY" run "$tmpd/prog.hny" --bytes > "$tmpd/bundle.txt" 2>"$tmpd/run.err" || {
      cat "$tmpd/run.err" >&2
      die "compile-witness: compiler execution failed"
    }
  fi

  local meta_line deva_line iast_line hny_file="$tmpd/compiled.hny"
  meta_line="$(LC_ALL=C awk '/^===HSX_META===$/{getline; print; exit}' "$tmpd/bundle.txt")"
  deva_line="$(LC_ALL=C awk '/^===HSX_DEVA===$/{getline; print; exit}' "$tmpd/bundle.txt")"
  iast_line="$(LC_ALL=C awk '/^===HSX_IAST===$/{getline; print; exit}' "$tmpd/bundle.txt")"
  LC_ALL=C awk '
    /^===HSX_HNY===$/ { in_hny = 1; next }
    /^===HSX_END===$/ { in_hny = 0; exit }
    in_hny { lines[++n] = $0 }
    END {
      while (n > 0 && lines[n] == "") n--
      for (i = 1; i <= n; i++) print lines[i]
    }
  ' "$tmpd/bundle.txt" > "$hny_file"

  local ok pol fam step_clean
  IFS=$'\t' read -r ok pol fam step_clean <<< "$meta_line"
  if [[ "${ok:-0}" != "1" || "${step_clean:-0}" != "1" || ! -s "$hny_file" ]]; then
    die "compile-witness: REFUSED malformed or non-step-clean witness (ok=${ok:-0} pol=${pol:-0} fam=${fam:-0} step_clean=${step_clean:-0})"
  fi

  if [[ -n "$emit_hsk" ]]; then
    mkdir -p "$(dirname "$emit_hsk")"
    printf '%s\n-- IAST: %s\n' "$deva_line" "$iast_line" > "$emit_hsk"
  fi

  local target_hny="$hny_file"
  if [[ -n "$out_hny" ]]; then
    mkdir -p "$(dirname "$out_hny")"
    cp "$hny_file" "$out_hny"
    target_hny="$out_hny"
  fi

  if (( verify == 1 )); then
    "$ROOT/hsc_gate.sh" "$target_hny" --standalone --orders 12 --assert-pass
    "$ROOT/audit_stepping.sh" --strict --no-c7-check "$target_hny" >/dev/null
  fi

  local sz sha
  sz="$(stat -c '%s' "$target_hny")"
  sha="$(sha256sum "$target_hny" | awk '{print $1}')"

  if [[ -n "$out_hny" ]]; then
    printf 'COMPILE_WITNESS_OK: pol=%s fam=%s step_clean=%s bytes=%s sha256=%s out=%s\n' \
      "$pol" "$fam" "$step_clean" "$sz" "$sha" "$out_hny"
  elif (( verify == 1 )); then
    printf 'COMPILE_WITNESS_OK: pol=%s fam=%s step_clean=%s bytes=%s sha256=%s\n' \
      "$pol" "$fam" "$step_clean" "$sz" "$sha"
  else
    cat "$target_hny"
  fi
}

cmd_dispatch() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_ast_parser.hny"
  require_lib "$ROOT/src/hsc_runtime_talk.hny"
  require_lib "$ROOT/src/hsc_epistemic_native.hny"
  require_lib "$ROOT/src/hsc_native_x86.hny"

  [[ $# -ge 1 ]] || die "usage: honeyspeakc.sh dispatch \"<sanskrit_term>\" [--w W ...]"
  local term="$1"
  shift

  # Reject embedded double-quotes or newlines (Honey V1 strings have no backslash escapes)
  if [[ "$term" == *\"* || "$term" == *$'\n'* ]]; then
    die "dispatch: term must not contain double quotes or newlines"
  fi

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --kind|--w|--h|--m|--ticks|--c0|--cr|--cl|--bias|--seed) shift 2 ;;
      *) die "dispatch: unknown option $1" ;;
    esac
  done

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    "$sbin" dispatch "$term"
    return 0
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_disp)"

  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" > "$tmpd/prog.hny"
  printf '\nask bytes(hsb_dispatch_v6("%s"))\n' "$term" >> "$tmpd/prog.hny"

  "$HNY" run "$tmpd/prog.hny" --bytes
}

cmd_model_physics() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"
  require_lib "$ROOT/src/hsc_geometry.hny"
  require_lib "$ROOT/src/hsc_epistemic_abi.hny"
  require_lib "$ROOT/src/hsc_model_physics.hny"

  local target="hny" mode=1 a1=3 a2=8 p1=17 p2=5 n_dirac=3 w=64 delta=17 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --target) target="$2"; shift 2 ;;
      --mode)   mode="$2"; shift 2 ;;
      --a1)     a1="$2"; shift 2 ;;
      --a2)     a2="$2"; shift 2 ;;
      --p1)     p1="$2"; shift 2 ;;
      --p2)     p2="$2"; shift 2 ;;
      --n)      n_dirac="$2"; shift 2 ;;
      --w)      w="$2"; shift 2 ;;
      --delta)  delta="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "model-physics: unknown option $1" ;;
    esac
  done

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    case "$target" in
      hny)
        if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$sbin" model-hny "$mode" "$a1" "$a2" > "$out"; else "$sbin" model-hny "$mode" "$a1" "$a2"; fi
        return 0 ;;
      cpe-avx2)
        [[ -n "$out" ]] || die "model-physics --target cpe-avx2 requires -o <out.elf>"
        mkdir -p "$(dirname "$out")"; "$sbin" model-cpe-avx2 "$p1" "$p2" > "$out"; chmod +x "$out"; return 0 ;;
      ew-x86)
        [[ -n "$out" ]] || die "model-physics --target ew-x86 requires -o <out.elf>"
        mkdir -p "$(dirname "$out")"; "$sbin" model-ew-x86 "$n_dirac" > "$out"; chmod +x "$out"; return 0 ;;
      cpe-spv)
        [[ -n "$out" ]] || die "model-physics --target cpe-spv requires -o <out.spv>"
        mkdir -p "$(dirname "$out")"; "$sbin" model-cpe-spv "$w" "$delta" > "$out"; return 0 ;;
      *) die "model-physics: --target must be hny|cpe-avx2|ew-x86|cpe-spv" ;;
    esac
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_mphys)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_geometry.hny" "$ROOT/src/hsc_epistemic_abi.hny" "$ROOT/src/hsc_model_physics.hny" > "$tmpd/prog.hny"

  case "$target" in
    hny)
      printf '\nask bytes(hsm_emit_model_hny(%s, %s, %s))\n' \
        "$(hny_num "$mode")" "$(hny_num "$a1")" "$(hny_num "$a2")" >> "$tmpd/prog.hny"
      if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$HNY" run "$tmpd/prog.hny" --bytes > "$out"; else "$HNY" run "$tmpd/prog.hny" --bytes; fi
      ;;
    cpe-avx2)
      [[ -n "$out" ]] || die "model-physics --target cpe-avx2 requires -o <out.elf>"
      printf '\nhsc_m_bin = hsm_emit_cpe_avx2_elf(%s, %s)\nask bytes(hsc_m_bin at [0], hsc_m_bin at [1])\n' \
        "$(hny_num "$p1")" "$(hny_num "$p2")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    ew-x86)
      [[ -n "$out" ]] || die "model-physics --target ew-x86 requires -o <out.elf>"
      printf '\nhsc_m_bin = hsm_emit_ew_x86_elf(%s)\nask bytes(hsc_m_bin at [0], hsc_m_bin at [1])\n' \
        "$(hny_num "$n_dirac")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    cpe-spv)
      [[ -n "$out" ]] || die "model-physics --target cpe-spv requires -o <out.spv>"
      printf '\nhsc_m_bin = hsm_emit_cpe_spv(%s, %s)\nask bytes(hsc_m_bin at [0], hsc_m_bin at [1])\n' \
        "$(hny_num "$w")" "$(hny_num "$delta")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      ;;
    *) die "model-physics: --target must be hny|cpe-avx2|ew-x86|cpe-spv" ;;
  esac
}

cmd_scout_silicon() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"
  require_lib "$ROOT/src/hsc_geometry.hny"
  require_lib "$ROOT/src/hsc_epistemic_abi.hny"
  require_lib "$ROOT/src/hsc_model_physics.hny"
  require_lib "$ROOT/src/hsc_scout_silicon.hny"

  local target="fermat-x86" base_odd=101 count=64 w=64 r_sq=4 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --target) target="$2"; shift 2 ;;
      --base)   base_odd="$2"; shift 2 ;;
      --count)  count="$2"; shift 2 ;;
      --w)      w="$2"; shift 2 ;;
      --r-sq)   r_sq="$2"; shift 2 ;;
      --r)      r_sq=$(( $2 * $2 )); shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "scout-silicon: unknown option $1" ;;
    esac
  done
  [[ -n "$out" ]] || die "scout-silicon: -o <out> is required"

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    mkdir -p "$(dirname "$out")"
    case "$target" in
      fermat-x86)            "$sbin" scout-fermat "$base_odd" "$count" > "$out"; chmod +x "$out"; return 0 ;;
      wheel-avx2)            "$sbin" scout-wheel "$base_odd" > "$out"; chmod +x "$out"; return 0 ;;
      scout-spv)             "$sbin" scout-spv "$w" "$base_odd" > "$out"; return 0 ;;
      holo-x86|holonomy-x86) "$sbin" scout-holo "$base_odd" "$count" > "$out"; chmod +x "$out"; return 0 ;;
      snf-x86)               "$sbin" scout-snf "$base_odd" "$count" > "$out"; chmod +x "$out"; return 0 ;;
      ico-x86)               "$sbin" scout-ico-x86 "$base_odd" "$count" "$r_sq" > "$out"; chmod +x "$out"; return 0 ;;
      ico-spv|holonomy-spv)  "$sbin" scout-ico-spv "$r_sq" > "$out"; return 0 ;;
      *) die "scout-silicon: --target must be fermat-x86|wheel-avx2|scout-spv|holo-x86|holonomy-x86|snf-x86|ico-x86|ico-spv|holonomy-spv" ;;
    esac
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_scout)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_geometry.hny" "$ROOT/src/hsc_epistemic_abi.hny" "$ROOT/src/hsc_model_physics.hny" "$ROOT/src/hsc_scout_silicon.hny" > "$tmpd/prog.hny"

  case "$target" in
    fermat-x86)
      printf '\nhsc_sk_bin = hsk_emit_fermat_batch_x86_elf(%s, %s)\nask bytes(hsc_sk_bin at [0], hsc_sk_bin at [1])\n' \
        "$(hny_num "$base_odd")" "$(hny_num "$count")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    wheel-avx2)
      printf '\nhsc_sk_bin = hsk_emit_wheel_sieve_avx2_elf(%s)\nask bytes(hsc_sk_bin at [0], hsc_sk_bin at [1])\n' \
        "$(hny_num "$base_odd")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    scout-spv)
      printf '\nhsc_sk_bin = hsk_emit_scout_spv(%s, %s)\nask bytes(hsc_sk_bin at [0], hsc_sk_bin at [1])\n' \
        "$(hny_num "$w")" "$(hny_num "$base_odd")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      ;;
    holo-x86|holonomy-x86)
      printf '\nhsc_sk_bin = hsk_holo_elf(%s, %s)\nask bytes(hsc_sk_bin at [0], hsc_sk_bin at [1])\n' \
        "$(hny_num "$base_odd")" "$(hny_num "$count")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    snf-x86)
      printf '\nhsc_sk_bin = hsk_snf_elf(%s, %s)\nask bytes(hsc_sk_bin at [0], hsc_sk_bin at [1])\n' \
        "$(hny_num "$base_odd")" "$(hny_num "$count")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    ico-x86)
      printf '\nhsc_sk_bin = hsk_ico_elf(%s, %s, %s)\nask bytes(hsc_sk_bin at [0], hsc_sk_bin at [1])\n' \
        "$(hny_num "$base_odd")" "$(hny_num "$count")" "$(hny_num "$r_sq")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    ico-spv|holonomy-spv)
      printf '\nhsc_sk_bin = hsk_ico_spirv(%s)\nask bytes(hsc_sk_bin at [0], hsc_sk_bin at [1])\n' \
        "$(hny_num "$r_sq")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      ;;
    *) die "scout-silicon: --target must be fermat-x86|wheel-avx2|scout-spv|holo-x86|holonomy-x86|snf-x86|ico-x86|ico-spv|holonomy-spv" ;;
  esac
}

cmd_parse() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_parser.hny"

  [[ $# -ge 1 ]] || die "usage: honeyspeakc.sh parse \"<src>\" [--emit ir|classify|jump|spirv|verilog] [-o out]"
  local src="$1"
  shift

  if [[ "$src" == *\"* || "$src" == *$'\n'* ]]; then
    die "parse: source must not contain double quotes or newlines"
  fi

  local emit="ir" out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --emit)   emit="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "parse: unknown option $1" ;;
    esac
  done

  local tmpd
  tmpd="$(make_tmpd hsc_parse)"

  case "$emit" in
    classify)
      cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_parser.hny" > "$tmpd/prog.hny"
      printf '\nhsc_p_src = "%s"\nask [hsp_classify_rule(hsc_p_src), hsp_is_step_clean(hsc_p_src)]\n' "$src" >> "$tmpd/prog.hny"
      local vals
      vals="$("$HNY" run "$tmpd/prog.hny" --values)"
      printf 'PARSE_CLASSIFY: %s\n' "$vals"
      ;;
    ir)
      cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_parser.hny" > "$tmpd/prog.hny"
      printf '\nhsc_p_src = "%s"\nhsc_p_ir = hsp_parse_ir(hsc_p_src)\nask [hsp_classify_rule(hsc_p_src), hsp_is_step_clean(hsc_p_src), hsi_ir_valid(hsc_p_ir), hsc_p_ir]\n' "$src" >> "$tmpd/prog.hny"
      local vals
      vals="$("$HNY" run "$tmpd/prog.hny" --values)"
      printf 'PARSE_IR: %s\n' "$vals"
      if [[ "$vals" =~ ^\[[0-9]+,[[:space:]]*0, ]] || [[ "$vals" =~ ^\[[0-9]+,[[:space:]]*1,[[:space:]]*0, ]]; then
        exit 1
      fi
      ;;
    jump)
      require_lib "$ROOT/src/hsc_jump_lower.hny"
      cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_jump_lower.hny" "$ROOT/src/hsc_parser.hny" > "$tmpd/prog.hny"
      printf '\nhsc_p_ir = hsp_parse_ir("%s")\nask bytes(hsj_emit_hny(hsc_p_ir))\n' "$src" >> "$tmpd/prog.hny"
      if [[ -n "$out" ]]; then
        mkdir -p "$(dirname "$out")"
        "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      else
        "$HNY" run "$tmpd/prog.hny" --bytes
      fi
      ;;
    spirv)
      require_lib "$ROOT/src/hsc_spirv.hny"
      cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_parser.hny" > "$tmpd/prog.hny"
      printf '\nhsc_p_ir = hsp_parse_ir("%s")\nhsc_p_bin = hsv_emit_spv(hsc_p_ir)\nask bytes(hsc_p_bin at [0], hsc_p_bin at [1])\n' "$src" >> "$tmpd/prog.hny"
      if [[ -n "$out" ]]; then
        mkdir -p "$(dirname "$out")"
        "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      else
        "$HNY" run "$tmpd/prog.hny" --bytes
      fi
      ;;
    verilog)
      require_lib "$ROOT/src/hsc_netlist.hny"
      cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_parser.hny" > "$tmpd/prog.hny"
      printf '\nhsc_p_ir = hsp_parse_ir("%s")\nask bytes(hsn_emit_verilog(hsc_p_ir))\n' "$src" >> "$tmpd/prog.hny"
      if [[ -n "$out" ]]; then
        mkdir -p "$(dirname "$out")"
        "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      else
        "$HNY" run "$tmpd/prog.hny" --bytes
      fi
      ;;
    *) die "parse: --emit must be ir|classify|jump|spirv|verilog" ;;
  esac
}

cmd_crt() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_crt_clocks.hny"

  local target="hny" p1=65537 p2=786433 p3=998244353 a=3 b=5 seed=7 ticks=1000000000000 w=64 c0=3 cr=5 bias=7 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --target) target="$2"; shift 2 ;;
      --p1)     p1="$2"; shift 2 ;;
      --p2)     p2="$2"; shift 2 ;;
      --p3)     p3="$2"; shift 2 ;;
      --a)      a="$2"; shift 2 ;;
      --b)      b="$2"; shift 2 ;;
      --seed)   seed="$2"; shift 2 ;;
      --ticks)  ticks="$2"; shift 2 ;;
      --w)      w="$2"; shift 2 ;;
      --c0)     c0="$2"; shift 2 ;;
      --cr)     cr="$2"; shift 2 ;;
      --bias)   bias="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "crt: unknown option $1" ;;
    esac
  done

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    case "$target" in
      hny)
        if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$sbin" crt-hny "$a" "$b" "$seed" "$ticks" > "$out"; else "$sbin" crt-hny "$a" "$b" "$seed" "$ticks"; fi
        return 0 ;;
      x86)
        [[ -n "$out" ]] || die "crt --target x86 requires -o <out.elf>"
        mkdir -p "$(dirname "$out")"; "$sbin" crt-x86 "$p1" "$p2" "$p3" "$a" "$seed" "$ticks" > "$out"; chmod +x "$out"; return 0 ;;
      spv)
        [[ -n "$out" ]] || die "crt --target spv requires -o <out.spv>"
        mkdir -p "$(dirname "$out")"; "$sbin" crt-spv "$p1" "$p2" "$w" "$c0" "$cr" "$bias" > "$out"; return 0 ;;
      *) die "crt: --target must be hny|x86|spv" ;;
    esac
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_crt)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_crt_clocks.hny" > "$tmpd/prog.hny"

  case "$target" in
    hny)
      printf '\nask bytes(hsc_emit_crt_hny(%s, %s, %s, %s))\n' \
        "$(hny_num "$a")" "$(hny_num "$b")" "$(hny_num "$seed")" "$(hny_num "$ticks")" >> "$tmpd/prog.hny"
      if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$HNY" run "$tmpd/prog.hny" --bytes > "$out"; else "$HNY" run "$tmpd/prog.hny" --bytes; fi
      ;;
    x86)
      [[ -n "$out" ]] || die "crt --target x86 requires -o <out.elf>"
      printf '\nhsc_c_bin = hsc_emit_crt_x86_elf(%s, %s, %s, %s, %s, %s)\nask bytes(hsc_c_bin at [0], hsc_c_bin at [1])\n' \
        "$(hny_num "$p1")" "$(hny_num "$p2")" "$(hny_num "$p3")" "$(hny_num "$a")" "$(hny_num "$seed")" "$(hny_num "$ticks")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      chmod +x "$out"
      ;;
    spv)
      [[ -n "$out" ]] || die "crt --target spv requires -o <out.spv>"
      printf '\nhsc_c_bin = hsc_emit_crt_spv(%s, %s, %s, %s, %s, %s)\nask bytes(hsc_c_bin at [0], hsc_c_bin at [1])\n' \
        "$(hny_num "$p1")" "$(hny_num "$p2")" "$(hny_num "$w")" "$(hny_num "$c0")" "$(hny_num "$cr")" "$(hny_num "$bias")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      ;;
    *) die "crt: --target must be hny|x86|spv" ;;
  esac
}

cmd_hex() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_geometry.hny"

  local target="hny" w=8 h=8 m=997 ticks=1000000 c0=3 cn=2 seed=7 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --target) target="$2"; shift 2 ;;
      --w)      w="$2"; shift 2 ;;
      --h)      h="$2"; shift 2 ;;
      --m)      m="$2"; shift 2 ;;
      --ticks)  ticks="$2"; shift 2 ;;
      --c0)     c0="$2"; shift 2 ;;
      --cn)     cn="$2"; shift 2 ;;
      --seed)   seed="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "hex: unknown option $1" ;;
    esac
  done

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    case "$target" in
      hny)
        if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$sbin" hex-hny "$w" "$h" "$m" "$ticks" "$c0" "$cn" "$seed" > "$out"; else "$sbin" hex-hny "$w" "$h" "$m" "$ticks" "$c0" "$cn" "$seed"; fi
        return 0 ;;
      spv)
        [[ -n "$out" ]] || die "hex --target spv requires -o <out.spv>"
        mkdir -p "$(dirname "$out")"; "$sbin" hex-spv "$w" "$h" "$m" "$c0" "$cn" > "$out"; return 0 ;;
      verilog)
        if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$sbin" hex-verilog "$w" "$h" "$m" "$c0" "$cn" > "$out"; else "$sbin" hex-verilog "$w" "$h" "$m" "$c0" "$cn"; fi
        return 0 ;;
      *) die "hex: --target must be hny|spv|verilog" ;;
    esac
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_hex)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_geometry.hny" > "$tmpd/prog.hny"

  case "$target" in
    hny)
      printf '\nask bytes(hsg_emit_hex_hny(%s, %s, %s, %s, %s, %s, %s))\n' \
        "$(hny_num "$w")" "$(hny_num "$h")" "$(hny_num "$m")" "$(hny_num "$ticks")" "$(hny_num "$c0")" "$(hny_num "$cn")" "$(hny_num "$seed")" >> "$tmpd/prog.hny"
      if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$HNY" run "$tmpd/prog.hny" --bytes > "$out"; else "$HNY" run "$tmpd/prog.hny" --bytes; fi
      ;;
    spv)
      [[ -n "$out" ]] || die "hex --target spv requires -o <out.spv>"
      printf '\nhsc_g_bin = hsg_emit_hex_spv(%s, %s, %s, %s, %s)\nask bytes(hsc_g_bin at [0], hsc_g_bin at [1])\n' \
        "$(hny_num "$w")" "$(hny_num "$h")" "$(hny_num "$m")" "$(hny_num "$c0")" "$(hny_num "$cn")" >> "$tmpd/prog.hny"
      mkdir -p "$(dirname "$out")"
      "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
      ;;
    verilog)
      printf '\nask bytes(hsg_emit_hex_verilog(%s, %s, %s, %s, %s))\n' \
        "$(hny_num "$w")" "$(hny_num "$h")" "$(hny_num "$m")" "$(hny_num "$c0")" "$(hny_num "$cn")" >> "$tmpd/prog.hny"
      if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$HNY" run "$tmpd/prog.hny" --bytes > "$out"; else "$HNY" run "$tmpd/prog.hny" --bytes; fi
      ;;
    *) die "hex: --target must be hny|spv|verilog" ;;
  esac
}

cmd_pca31() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_geometry.hny"

  local sq=4 hex=6 ten=10 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --sq)     sq="$2"; shift 2 ;;
      --hex)    hex="$2"; shift 2 ;;
      --ten)    ten="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "pca31: unknown option $1" ;;
    esac
  done
  [[ -n "$out" ]] || die "pca31: -o <out.elf> is required"

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    mkdir -p "$(dirname "$out")"; "$sbin" pca31 "$sq" "$hex" "$ten" > "$out"; chmod +x "$out"; return 0
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_pca31)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_geometry.hny" > "$tmpd/prog.hny"
  printf '\nhsc_g_bin = hsg_emit_pca31_avx2_elf(%s, %s, %s)\nask bytes(hsc_g_bin at [0], hsc_g_bin at [1])\n' \
    "$(hny_num "$sq")" "$(hny_num "$hex")" "$(hny_num "$ten")" >> "$tmpd/prog.hny"
  mkdir -p "$(dirname "$out")"
  "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  chmod +x "$out"
}

cmd_steel_bar() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_geometry.hny"

  local n=100 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --n)      n="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "steel-bar: unknown option $1" ;;
    esac
  done

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$sbin" steel-bar "$n" > "$out"; else "$sbin" steel-bar "$n"; fi
    return 0
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_gsb)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_geometry.hny" > "$tmpd/prog.hny"
  printf '\nask bytes(hsg_emit_gsb_hny(%s))\n' "$(hny_num "$n")" >> "$tmpd/prog.hny"
  if [[ -n "$out" ]]; then mkdir -p "$(dirname "$out")"; "$HNY" run "$tmpd/prog.hny" --bytes > "$out"; else "$HNY" run "$tmpd/prog.hny" --bytes; fi
}

cmd_wheel() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_spirv.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_geometry.hny"

  local k=7 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --k)      k="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "wheel: unknown option $1" ;;
    esac
  done
  [[ -n "$out" ]] || die "wheel: -o <out.elf> is required"

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    mkdir -p "$(dirname "$out")"; "$sbin" wheel "$k" > "$out"; chmod +x "$out"; return 0
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_whl)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_geometry.hny" > "$tmpd/prog.hny"
  printf '\nhsc_g_bin = hsg_emit_wheel_avx2_elf(%s)\nask bytes(hsc_g_bin at [0], hsc_g_bin at [1])\n' "$(hny_num "$k")" >> "$tmpd/prog.hny"
  mkdir -p "$(dirname "$out")"
  "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  chmod +x "$out"
}

cmd_judge_elf() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"
  require_lib "$ROOT/src/hsc_epistemic_abi.hny"

  local m1=4 r1=1 m2=6 r2=3 q=12 out=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --m1)     m1="$2"; shift 2 ;;
      --r1)     r1="$2"; shift 2 ;;
      --m2)     m2="$2"; shift 2 ;;
      --r2)     r2="$2"; shift 2 ;;
      --q)      q="$2"; shift 2 ;;
      -o|--out) out="$2"; shift 2 ;;
      *) die "judge-elf: unknown option $1" ;;
    esac
  done
  [[ -n "$out" ]] || die "judge-elf: -o <out.elf> is required"

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    mkdir -p "$(dirname "$out")"; "$sbin" judge-elf "$m1" "$r1" "$m2" "$r2" "$q" > "$out"; chmod +x "$out"; return 0
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_jdg)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_epistemic_abi.hny" > "$tmpd/prog.hny"
  printf '\nhsc_e_bin = hse_emit_judge_x86_elf(%s, %s, %s, %s, %s)\nask bytes(hsc_e_bin at [0], hsc_e_bin at [1])\n' \
    "$(hny_num "$m1")" "$(hny_num "$r1")" "$(hny_num "$m2")" "$(hny_num "$r2")" "$(hny_num "$q")" >> "$tmpd/prog.hny"
  mkdir -p "$(dirname "$out")"
  "$HNY" run "$tmpd/prog.hny" --bytes > "$out"
  chmod +x "$out"
}

cmd_rtl_equiv() {
  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"
  require_lib "$ROOT/src/hsc_epistemic_abi.hny"

  local m=997 c0=3 cr=5 cl=2 seed=11
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --m)    m="$2"; shift 2 ;;
      --c0)   c0="$2"; shift 2 ;;
      --cr)   cr="$2"; shift 2 ;;
      --cl)   cl="$2"; shift 2 ;;
      --seed) seed="$2"; shift 2 ;;
      *) die "rtl-equiv: unknown option $1" ;;
    esac
  done

  if hsc_use_silicon; then
    local sbin="${HSC_SILICON_BIN:-$ROOT/out/hsc_silicon.elf}"
    local eq
    eq="$("$sbin" rtl-equiv "$m" "$c0" "$cr" "$cl" "$seed" | tr -d '[:space:]')"
    printf 'RTL_EQUIV: equiv=%s m=%s c0=%s cr=%s cl=%s seed=%s\n' "$eq" "$m" "$c0" "$cr" "$cl" "$seed"
    [[ "$eq" == "1" ]] || exit 1
    return 0
  fi

  local tmpd
  tmpd="$(make_tmpd hsc_rtle)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_epistemic_abi.hny" > "$tmpd/prog.hny"
  printf '\nask hse_prove_rtl_equiv_8(%s, %s, %s, %s, %s)\n' \
    "$(hny_num "$m")" "$(hny_num "$c0")" "$(hny_num "$cr")" "$(hny_num "$cl")" "$(hny_num "$seed")" >> "$tmpd/prog.hny"
  local eq
  eq="$("$HNY" run "$tmpd/prog.hny" --values | tr -d '[:space:]')"
  printf 'RTL_EQUIV: equiv=%s m=%s c0=%s cr=%s cl=%s seed=%s\n' "$eq" "$m" "$c0" "$cr" "$cl" "$seed"
  [[ "$eq" == "1" ]] || exit 1
}

cmd_unify_summary() {
  if [[ "${1:-}" == "--live" ]]; then
    local l1=0 l2=0 l3=0 ln cols=0
    local -a all_files=()
    if [[ -f "$HS_ROOT/libs.list" ]]; then
      while IFS= read -r ln; do
        ln="${ln%$'\r'}"; [[ -z "$ln" || "$ln" == \#* ]] && continue
        [[ -f "$HS_ROOT/$ln" ]] && { all_files+=("$HS_ROOT/$ln"); l1=$((l1 + 1)); }
      done < "$HS_ROOT/libs.list"
    fi
    if [[ -f "$ROOT/libs.list" ]]; then
      while IFS= read -r ln; do
        ln="${ln%$'\r'}"; [[ -z "$ln" || "$ln" == \#* ]] && continue
        [[ -f "$ROOT/$ln" ]] && { all_files+=("$ROOT/$ln"); l2=$((l2 + 1)); }
      done < "$ROOT/libs.list"
    fi
    if [[ -d "$HSW_ROOT/src" ]]; then
      local sf
      for sf in "$HSW_ROOT"/src/hsw_*.hny; do
        [[ -f "$sf" ]] && { all_files+=("$sf"); l3=$((l3 + 1)); }
      done
    fi
    if (( ${#all_files[@]} > 0 )); then
      cols=$(grep -hE '^[A-Za-z_][A-Za-z0-9_]*[[:space:]]*(\(|=)' "${all_files[@]}" \
        | sed -E 's/^([A-Za-z_][A-Za-z0-9_]*).*/\1/' | sort | uniq -d | wc -l)
    fi
    printf '{"version":"%s","layer1_honeyspeak":%d,"layer2_honeyspeakc":%d,"layer3_honeyswarm":%d,"unified_nativity_total":%d,"collisions":%d,"commands":17,"c13_families":32}\n' \
      "$HSC_VER" "$l1" "$l2" "$l3" "$((l1 + l2 + l3))" "$cols"
    return 0
  fi

  require_hny
  require_lib "$ROOT/src/hsc_ir.hny"
  require_lib "$ROOT/src/hsc_silicon.hny"
  require_lib "$ROOT/src/hsc_netlist.hny"
  require_lib "$ROOT/src/hsc_epistemic_abi.hny"

  local tmpd
  tmpd="$(make_tmpd hsc_usum)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_epistemic_abi.hny" > "$tmpd/prog.hny"
  printf '\nask bytes(hse_unify_summary)\n' >> "$tmpd/prog.hny"
  "$HNY" run "$tmpd/prog.hny" --bytes
}

cmd_unify_shake() {
  require_hny
  local entry_expr="" out_file="" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_file="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      -*) die "unify-shake: unknown option $1" ;;
      *)
        if [[ -z "$entry_expr" ]]; then entry_expr="$1"; else die "unify-shake: unexpected arg $1"; fi
        shift
        ;;
    esac
  done
  [[ -n "$entry_expr" && -n "$out_file" ]] || die "usage: honeyspeakc.sh unify-shake \"<entry_expr>\" -o <out.hny> [--verify]"

  local tmpd
  tmpd="$(make_tmpd hsc_ushake)"
  local bundle="$tmpd/unified126.hny"
  : > "$bundle"
  local l_base=0 l_hsc=0 ln

  # Load complete closed Layer-1+3 stack (latest swarm<N>.hny unified HoneySpeak+HoneyMind+HoneySwarm bundle)
  local swarm_bundle=""
  swarm_bundle="$(ls -1 "$HSW_ROOT"/state/compiled/swarm[0-9]*.hny 2>/dev/null | sort -V | tail -n 1 || true)"
  if [[ -n "$swarm_bundle" && -f "$swarm_bundle" ]]; then
    cat "$swarm_bundle" >> "$bundle"
    printf '\n' >> "$bundle"
    l_base="$(basename "$swarm_bundle" | sed -E 's/^swarm([0-9]+)\.hny$/\1/')"
  elif [[ -f "$HS_ROOT/libs.list" ]]; then
    while IFS= read -r ln; do
      ln="${ln%$'\r'}"
      [[ -z "$ln" || "$ln" == \#* ]] && continue
      if [[ -f "$HS_ROOT/$ln" ]]; then
        cat "$HS_ROOT/$ln" >> "$bundle"; printf '\n' >> "$bundle"; l_base=$((l_base + 1))
      fi
    done < "$HS_ROOT/libs.list"
  fi
  # Load Layer 2: all 13 HoneySpeakC v0.4.0 compiler layers (C1..C13)
  while IFS= read -r ln; do
    ln="${ln%$'\r'}"
    [[ -z "$ln" || "$ln" == \#* ]] && continue
    if [[ -f "$ROOT/$ln" ]]; then
      cat "$ROOT/$ln" >> "$bundle"; printf '\n' >> "$bundle"; l_hsc=$((l_hsc + 1))
    fi
  done < "$ROOT/libs.list"

  local stats_file="$tmpd/stats.txt"
  mkdir -p "$(dirname "$out_file")"
  run_treeshake_fast "$bundle" "$entry_expr" "$out_file" "$stats_file"

  local in_defs out_defs in_bytes out_bytes saved_pct
  read -r in_defs out_defs < "$stats_file"
  in_bytes="$(wc -c < "$bundle" | tr -d '[:space:]')"
  out_bytes="$(wc -c < "$out_file" | tr -d '[:space:]')"
  saved_pct="$(LC_ALL=C awk -v a="$in_bytes" -v b="$out_bytes" 'BEGIN{ if (a < 1) printf "0.00"; else printf "%.2f", (1.0 - (b / a)) * 100.0 }')"

  printf 'UNIFY_SHAKE_OK: ecosystem_libs=%s+%s=%s in_bytes=%s out_bytes=%s in_defs=%s out_defs=%s saved_pct=%s%%\n' \
    "$l_base" "$l_hsc" "$((l_base + l_hsc))" "$in_bytes" "$out_bytes" "$in_defs" "$out_defs" "$saved_pct"

  if (( verify == 1 )); then
    local full_run="$tmpd/full_run.hny"
    LC_ALL=C awk '!/^[ \t]*ask[ \t]+/' "$bundle" > "$full_run"
    printf '\nask %s\n' "$entry_expr" >> "$full_run"

    local t0 t1 t2 t3 full_ms shaken_ms speedup
    t0="$(date +%s%3N)"
    "$HNY" run "$full_run" --values > "$tmpd/full.out" 2>"$tmpd/full.err" || \
      { cat "$tmpd/full.err" >&2; die "unified 3-layer full evaluation failed"; }
    t1="$(date +%s%3N)"
    full_ms=$((t1 - t0))

    t2="$(date +%s%3N)"
    "$HNY" run "$out_file" --values > "$tmpd/shaken.out" 2>"$tmpd/shaken.err" || \
      { cat "$tmpd/shaken.err" >&2; die "unified 3-layer shaken evaluation failed"; }
    t3="$(date +%s%3N)"
    shaken_ms=$((t3 - t2))

    if grep -qiE 'a wall|a choice|refused|error' "$tmpd/full.out" "$tmpd/full.err" "$tmpd/shaken.out" "$tmpd/shaken.err"; then
      cat "$tmpd/full.out" "$tmpd/full.err" "$tmpd/shaken.out" "$tmpd/shaken.err" >&2
      die "UNIFY_SHAKE_VERIFY_FAIL: wall or choice detected"
    fi
    if ! cmp -s "$tmpd/full.out" "$tmpd/shaken.out"; then
      echo "UNIFY_SHAKE_VERIFY_FAIL: outputs differ!" >&2
      diff -u "$tmpd/full.out" "$tmpd/shaken.out" >&2 || true
      exit 1
    fi
    speedup="$(LC_ALL=C awk -v a="$full_ms" -v b="$shaken_ms" 'BEGIN{ if (b < 1) b = 1; printf "%.2f", a / b }')"
    printf 'UNIFY_SHAKE_VERIFY_OK: bit_exact=1 full_ms=%s shaken_ms=%s speedup=%sx\n' \
      "$full_ms" "$shaken_ms" "$speedup"
  fi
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
  run_treeshake_fast "$stage0" "$entry" "$stage1" "$tmpd/st1.stats"
  "$HNY" run "$stage1" --bytes > "$rtl1"

  # Stage 1 -> Stage 2 (tree-shake Stage 1 again to prove fixed point)
  run_treeshake_fast "$stage1" "$entry" "$stage2" "$tmpd/st2.stats"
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
    compile)              cmd_compile "$@" ;;
    desugar)              cmd_desugar "$@" ;;
    resolve)              cmd_resolve "$@" ;;
    diag)                 cmd_diag "$@" ;;
    check-syntax)         cmd_check_syntax "$@" ;;
    imports)              cmd_imports "$@" ;;
    silicon-ast)          cmd_silicon_ast "$@" ;;
    talk-build)           cmd_talk_build "$@" ;;
    check)                cmd_check "$@" ;;
    compile-sanskrit)     cmd_compile_sanskrit "$@" ;;
    build-compiler)       cmd_build_compiler "$@" ;;
    build-silicon)        cmd_build_silicon "$@" ;;
    build-treeshaker)     cmd_build_treeshaker "$@" ;;
    build-auditor)        cmd_build_auditor "$@" ;;
    build-witness)        cmd_build_witness "$@" ;;
    build-graphify)       cmd_build_graphify "$@" ;;
    build-desugar)        cmd_build_desugar "$@" ;;
    build-unified-silicon) cmd_build_unified_silicon "$@" ;;
    build-talk)           cmd_build_talk "$@" ;;
    build-talk-compiler)  cmd_build_talk_compiler "$@" ;;
    build-checker)        cmd_build_checker "$@" ;;
    build-all)            cmd_build_all "$@" ;;
    treeshake)            cmd_treeshake "$@" ;;
    parse)                cmd_parse "$@" ;;
    compile-witness)      cmd_compile_witness "$@" ;;
    jump)                 cmd_jump "$@" ;;
    spirv)                cmd_spirv "$@" ;;
    elf-x86)              cmd_elf_x86 "$@" ;;
    elf-avx2)             cmd_elf_avx2 "$@" ;;
    elf-riscv)            cmd_elf_riscv "$@" ;;
    netlist)              cmd_netlist "$@" ;;
    crt)                  cmd_crt "$@" ;;
    hex)                  cmd_hex "$@" ;;
    pca31)                cmd_pca31 "$@" ;;
    steel-bar)            cmd_steel_bar "$@" ;;
    wheel)                cmd_wheel "$@" ;;
    judge-elf)            cmd_judge_elf "$@" ;;
    rtl-equiv)            cmd_rtl_equiv "$@" ;;
    model-physics)        cmd_model_physics "$@" ;;
    scout-silicon)        cmd_scout_silicon "$@" ;;
    unify-summary)        cmd_unify_summary "$@" ;;
    unify-shake)          cmd_unify_shake "$@" ;;
    dispatch)             cmd_dispatch "$@" ;;
    self-host)            cmd_self_host "$@" ;;
    audit-stepping)       exec "$ROOT/audit_stepping.sh" "$@" ;;
    graphify)             exec "$ROOT/build_graphify.sh" "$@" ;;
    help|-h|--help)       usage ;;
    *)                    die "unknown subcommand: $cmd (try 'help')" ;;
  esac
}

main "$@"
