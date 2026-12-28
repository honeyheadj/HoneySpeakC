#!/usr/bin/env bash
# HoneySpeak Ecosystem Unified Graphify Builder (`build_graphify.sh`, v0.9.0)
# 100% Pure HoneySpeak (`out/hsc_graphify.elf`, ~31x faster than AWK+jq!) + POSIX Bash fallback.
# ZERO Python, ZERO Rust, ZERO Node.js.
# Builds a schema-exact Graphify v1 node-link graph (`graphify-out/graph.json`)
# unifying:
#   - AGDEV/honeyspeak   (45 unified libs L1..L12 + 22 examples + CLI scripts, read-only)
#   - AGDEV/honeyspeakc  (13 pure compiler layers C1..C13 + tests + CLI/MCP)
#   - AGDEV/HoneySwarm   (pure swarm libs #106+ + tests + CLI scripts, read-only)
#
# Usage: ./build_graphify.sh [OUT_JSON]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HS_ROOT="${HONEYSPEAK_ROOT:-/home/kingchipo/AGDEV/honeyspeak}"
HSW_ROOT="${HONEYSWARM_ROOT:-/home/kingchipo/AGDEV/HoneySwarm}"
OUT_JSON="${1:-$ROOT/graphify-out/graph.json}"
mkdir -p "$(dirname "$OUT_JSON")"

COMMIT_SHA="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || echo 'unknown')"
TMPD="$(mktemp -d "/tmp/hsc_graphify_${$}_XXXXXX")"
trap 'rm -rf "${TMPD:-}"' EXIT

MANIFEST="$TMPD/files.tsv"
: > "$MANIFEST"

add_entry() {
  local abs="$1" repo="$2" rel="$3" role="$4" layer="$5" comm="$6" lang="$7"
  [[ -f "$abs" ]] || return 0
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$abs" "$repo" "$rel" "$role" "$layer" "$comm" "$lang" >> "$MANIFEST"
}

# 1. HoneySpeak v1.6.0 (45 unified libs + 22 examples + CLI) — strictly read-only
if [[ -f "$HS_ROOT/libs.list" ]]; then
  while IFS= read -r ln; do
    ln="${ln%$'\r'}"
    [[ -z "$ln" || "$ln" == \#* ]] && continue
    layer="HoneySpeak Core"; comm=10
    case "$ln" in
      src/unified/core.hny|src/unified/sandhi_tools.hny|src/unified/rupa_engine.hny) layer="HS L1-L2 Core & Sandhi"; comm=10 ;;
      src/vcheck.hny|src/speak.hny|src/scene.hny|src/tour.hny) layer="HS L3-L4 Grammar & Scene"; comm=11 ;;
      src/unified/gfx.hny|src/unified/film.hny|src/unified/tour3d.hny) layer="HS L5 2D/3D Graphics & Film"; comm=12 ;;
      src/unified/native_*) layer="HS L6 Native Honey V1"; comm=13 ;;
      src/unified/api_*) layer="HS L7 Honey API Math"; comm=14 ;;
      src/unified/hx_*) layer="HS L8 Honey Extract"; comm=15 ;;
      src/unified/mem_*) layer="HS L9 HoneyMem"; comm=16 ;;
      src/unified/snd_*|src/unified/lt_*|src/unified/pc_*|src/unified/bp_*) layer="HS L10 HoneySound & Light"; comm=17 ;;
      src/unified/im_*) layer="HS L11 HoneyMind Primitives"; comm=18 ;;
      src/unified/world_*) layer="HS L12 World Engine & 4D-ESFR"; comm=19 ;;
    esac
    add_entry "$HS_ROOT/$ln" "honeyspeak" "honeyspeak/$ln" "library" "$layer" "$comm" "honey"
  done < "$HS_ROOT/libs.list"
  for ex in "$HS_ROOT"/examples/[0-9]*.hny; do
    [[ -f "$ex" ]] || continue
    bn="$(basename "$ex")"
    add_entry "$ex" "honeyspeak" "honeyspeak/examples/$bn" "example" "HS Examples" 20 "honey"
  done
  add_entry "$HS_ROOT/honeyspeak.sh"      "honeyspeak" "honeyspeak/honeyspeak.sh"      "cli" "HS CLI & Gate" 21 "bash"
  add_entry "$HS_ROOT/honeyspeak_gate.sh" "honeyspeak" "honeyspeak/honeyspeak_gate.sh" "cli" "HS CLI & Gate" 21 "bash"
fi

# 2. HoneySpeakC (13 self-hosted compiler layers + tests + CLI/MCP)
if [[ -f "$ROOT/libs.list" ]]; then
  while IFS= read -r ln; do
    ln="${ln%$'\r'}"
    [[ -z "$ln" || "$ln" == \#* ]] && continue
    layer="HoneySpeakC Compiler"; comm=30
    case "$ln" in
      src/hsc_ir.hny)               layer="HSC C1 Jump IR & Binary Algebra"; comm=30 ;;
      src/hsc_treeshake.hny)        layer="HSC C2 Sanskrit Front-End & TreeShake"; comm=31 ;;
      src/hsc_jump_lower.hny)       layer="HSC C3 Algebraic Jump Lowering"; comm=32 ;;
      src/hsc_spirv.hny)            layer="HSC C4 Direct SPIR-V 1.3 GPU"; comm=33 ;;
      src/hsc_silicon.hny)          layer="HSC C5 Direct Silicon ELF-64"; comm=34 ;;
      src/hsc_netlist.hny)          layer="HSC C6 Direct Verilog Systolic RTL"; comm=35 ;;
      src/hsc_parser.hny)           layer="HSC C7 Source Parser & Linearity Front-End"; comm=36 ;;
      src/hsc_crt_clocks.hny)       layer="HSC C8 Multi-Prime Clock & Exact CRT Silicon"; comm=37 ;;
      src/hsc_geometry.hny)         layer="HSC C9 Hexagonal, 31-Plane & M7 Silicon"; comm=38 ;;
      src/hsc_epistemic_abi.hny)    layer="HSC C10 Epistemic ABI, RTL Prover & Unifier"; comm=39 ;;
      src/hsc_model_physics.hny)    layer="HSC C11 Honey Model v0.90 Physics & Cyclotomic Silicon"; comm=40 ;;
      src/hsc_scout_silicon.hny)    layer="HSC C12 Native Silicon Batch Scout (x86-64/AVX2/SPIR-V)"; comm=41 ;;
      src/hsc_witness_compiler.hny) layer="HSC C13 Native HoneySpeak Witness Compiler (HSX-1.0)"; comm=42 ;;
    esac
    add_entry "$ROOT/$ln" "honeyspeakc" "honeyspeakc/$ln" "library" "$layer" "$comm" "honey"
  done < "$ROOT/libs.list"
  for tf in "$ROOT"/tests/t[0-9]*.hny; do
    [[ -f "$tf" ]] || continue
    bn="$(basename "$tf")"
    add_entry "$tf" "honeyspeakc" "honeyspeakc/tests/$bn" "test" "HSC Tests" 43 "honey"
  done
  for sc in honeyspeakc.sh hsc_gate.sh mcp_server.sh verify_all.sh build_graphify.sh audit_stepping.sh; do
    add_entry "$ROOT/$sc" "honeyspeakc" "honeyspeakc/$sc" "cli" "HSC CLI & MCP" 44 "bash"
  done
fi

# 3. HoneySwarm (pure swarm layers + tests + CLI) — strictly read-only
if [[ -d "$HSW_ROOT/src" ]]; then
  for sf in "$HSW_ROOT"/src/hsw_*.hny; do
    [[ -f "$sf" ]] || continue
    bn="$(basename "$sf")"
    add_entry "$sf" "HoneySwarm" "HoneySwarm/src/$bn" "library" "HoneySwarm Pure Libs" 45 "honey"
  done
  for tf in "$HSW_ROOT"/tests/t[0-9]*.hny; do
    [[ -f "$tf" ]] || continue
    bn="$(basename "$tf")"
    add_entry "$tf" "HoneySwarm" "HoneySwarm/tests/$bn" "test" "HoneySwarm Tests" 46 "honey"
  done
  for sc in honeyswarm.sh swarm_improve.sh swarm_gate.sh curriculum_ingest.sh lib_manifest.sh lib_lock.sh gpu_talk_worker.sh carry_federate.sh inbox_audit.sh verify_all.sh; do
    add_entry "$HSW_ROOT/$sc" "HoneySwarm" "HoneySwarm/$sc" "cli" "HoneySwarm CLI & Engine" 47 "bash"
  done
fi

# Fast self-hosted pure-HoneySpeak native Graphify builder (`out/hsc_graphify.elf`, compiled from `progs/graphify.hny`).
# Falls back cleanly to reference AWK+jq during bootstrap or when `HSC_GRAPHIFY_ENGINE=awk`.
GRAPHIFY_BIN="${HSC_GRAPHIFY_BIN:-$ROOT/out/hsc_graphify.elf}"
if [[ "${HSC_GRAPHIFY_ENGINE:-auto}" != "awk" && -x "$GRAPHIFY_BIN" ]]; then
  if NAT_OUT="$("$GRAPHIFY_BIN" "$MANIFEST" "$COMMIT_SHA" "${OUT_JSON}.tmp" 2>/dev/null)" && [[ -s "${OUT_JSON}.tmp" ]]; then
    mv "${OUT_JSON}.tmp" "$OUT_JSON"
    SZ="$(stat -c '%s' "$OUT_JSON")"
    ST="${NAT_OUT#GRAPHIFY_NATIVE_OK: }"
    echo "GRAPHIFY_BUILT_OK: out=$OUT_JSON bytes=$SZ commit=${COMMIT_SHA:0:7} $ST"
    exit 0
  fi
  rm -f "${OUT_JSON}.tmp"
fi

# Single-pass pure awk extractor -> emits NDJSON nodes and edges (ZERO Python!)
NODES_ND="$TMPD/nodes.ndjson"
LINKS_ND="$TMPD/links.ndjson"
STATS_OUT="$TMPD/stats.txt"

LC_ALL=C awk -F'\t' \
  -v n_out="$NODES_ND" -v l_out="$LINKS_ND" -v s_out="$STATS_OUT" '
function jesc(s) {
  gsub(/\\/, "\\\\", s);
  gsub(/"/, "\\\"", s);
  gsub(/\t/, "\\t", s);
  gsub(/\r/, "", s);
  gsub(/\n/, "\\n", s);
  return s;
}
function clean_id(s) {
  gsub(/[^A-Za-z0-9_]/, "_", s);
  return s;
}
function strip_comment_and_strings(line,   out, i, n, ch, ch2, in_str) {
  n = length(line);
  in_str = 0;
  out = "";
  for (i = 1; i <= n; i++) {
    ch = substr(line, i, 1);
    if (in_str) {
      if (ch == "\"") in_str = 0;
      out = out " ";
    } else {
      if (ch == "\"") {
        in_str = 1;
        out = out " ";
      } else if (ch == "-" && i < n && substr(line, i + 1, 1) == "-") {
        break;
      } else {
        out = out ch;
      }
    }
  }
  return out;
}
function add_edge(src, dst, rel, ctx, sf, loc,   k) {
  if (src == "" || dst == "" || src == dst) return;
  k = src SUBSEP dst SUBSEP rel;
  if (k in edge_seen) return;
  edge_seen[k] = 1;
  n_edges++;
  printf "{\"source\":\"%s\",\"target\":\"%s\",\"relation\":\"%s\",\"_origin\":\"ast\",\"confidence\":\"EXTRACTED\",\"confidence_score\":1.0,\"context\":\"%s\",\"source_file\":\"%s\",\"source_location\":\"%s\",\"weight\":1.0}\n", \
    jesc(src), jesc(dst), jesc(rel), jesc(ctx), jesc(sf), jesc(loc) > l_out;
}
BEGIN {
  # Honey V1 built-in & reserved words excluded from user symbol call targets
  bs = "ask after along and at beat block born bytes carry crystal decided digit digest div engine factor family figures file fits five fluid flux front gcd gluing grades grow grown grows growth hall here holding know land length lift light link mod next now number off on or order pi plant primes ratio read reading rotations same scale shape sound space square stage state supply text total tower turn until where whole zero";
  nb = split(bs, ba, " ");
  for (i = 1; i <= nb; i++) builtin[ba[i]] = 1;
  n_files = 0; n_nodes = 0; n_edges = 0; n_defs = 0; n_asks = 0; n_bash = 0;
}
{
  abs_p = $1; repo = $2; rel_p = $3; role = $4; layer = $5; comm = $6 + 0; lang = $7;
  n_files++;
  f_abs[n_files] = abs_p;
  f_repo[n_files] = repo;
  f_rel[n_files] = rel_p;
  f_role[n_files] = role;
  f_layer[n_files] = layer;
  f_comm[n_files] = comm;
  f_lang[n_files] = lang;
  fid = (lang == "honey" ? "hny_file_" : "sh_file_") clean_id(rel_p);
  f_id[n_files] = fid;

  n_nodes++;
  printf "{\"id\":\"%s\",\"label\":\"%s\",\"_callable\":false,\"_origin\":\"ast\",\"community\":%d,\"file_type\":\"code\",\"metadata\":{\"language\":\"%s\",\"kind\":\"file\",\"role\":\"%s\",\"repo\":\"%s\",\"layer\":\"%s\"},\"norm_label\":\"%s\",\"source_file\":\"%s\",\"source_location\":\"L1\"}\n", \
    jesc(fid), jesc(rel_p), comm, jesc(lang), jesc(role), jesc(repo), jesc(layer), jesc(tolower(rel_p)), jesc(rel_p) > n_out;
}
END {
  # Pass 1: Extract every Honey top-level definition, ask expression, and Bash function
  for (fi = 1; fi <= n_files; fi++) {
    abs_p = f_abs[fi]; repo = f_repo[fi]; rel_p = f_rel[fi]; role = f_role[fi];
    layer = f_layer[fi]; comm = f_comm[fi]; lang = f_lang[fi]; fid = f_id[fi];
    lno = 0;
    while ((getline raw < abs_p) > 0) {
      lno++;
      sub(/\r$/, "", raw);
      if (lang == "honey") {
        code = strip_comment_and_strings(raw);
        if (code ~ /^[ \t]*$/) continue;
        # Check ask statement
        if (code ~ /^[ \t]*ask[ \t]+/) {
          expr = code;
          sub(/^[ \t]*ask[ \t]+/, "", expr);
          n_asks++;
          a_fid[n_asks] = fid;
          a_rel[n_asks] = rel_p;
          a_lno[n_asks] = lno;
          a_expr[n_asks] = expr;
          continue;
        }
        # Top-level function: name(args) = rhs
        if (match(code, /^[A-Za-z][A-Za-z0-9_]*[ \t]*\([^)]*\)[ \t]*=/)) {
          lhs = substr(code, 1, RLENGTH - 1);
          rhs = substr(code, RLENGTH + 1);
          sym = lhs; sub(/[ \t]*\(.*/, "", sym);
          pstr = lhs; sub(/^[^(]*\(/, "", pstr); sub(/\).*/, "", pstr);
          if (!(sym in builtin)) {
            sid = "hny_sym_" sym;
            if (sid in node_seen) sid = "hny_sym_" clean_id(repo) "_" sym;
            if (!(sid in node_seen)) {
              node_seen[sid] = 1;
              if (role == "library" || !(sym in sym_id)) {
                sym_id[sym] = sid;
                sym_fid[sym] = fid;
              }
              n_nodes++;
              printf "{\"id\":\"%s\",\"label\":\"%s()\",\"_callable\":true,\"_origin\":\"ast\",\"community\":%d,\"file_type\":\"code\",\"metadata\":{\"language\":\"honey\",\"kind\":\"honey_rule\",\"repo\":\"%s\",\"layer\":\"%s\"},\"norm_label\":\"%s()\",\"source_file\":\"%s\",\"source_location\":\"L%d\"}\n", \
                jesc(sid), jesc(sym), comm, jesc(repo), jesc(layer), jesc(tolower(sym)), jesc(rel_p), lno > n_out;
              add_edge(fid, sid, "defines", "define", rel_p, "L" lno);
            }
            n_defs++;
            d_sid[n_defs] = sid; d_sym[n_defs] = sym; d_pstr[n_defs] = pstr;
            d_rhs[n_defs] = rhs; d_rel[n_defs] = rel_p; d_lno[n_defs] = lno; d_fid[n_defs] = fid;
          }
          continue;
        }
        # Top-level binding: NAME = rhs (not ==)
        if (match(code, /^[A-Za-z][A-Za-z0-9_]*[ \t]*=[^=]/)) {
          eqpos = index(code, "=");
          sym = substr(code, 1, eqpos - 1);
          gsub(/[ \t]+$/, "", sym);
          rhs = substr(code, eqpos + 1);
          if (!(sym in builtin)) {
            sid = "hny_sym_" sym;
            if (sid in node_seen) sid = "hny_sym_" clean_id(repo) "_" sym;
            if (!(sid in node_seen)) {
              node_seen[sid] = 1;
              if (role == "library" || !(sym in sym_id)) {
                sym_id[sym] = sid;
                sym_fid[sym] = fid;
              }
              n_nodes++;
              printf "{\"id\":\"%s\",\"label\":\"%s\",\"_callable\":false,\"_origin\":\"ast\",\"community\":%d,\"file_type\":\"code\",\"metadata\":{\"language\":\"honey\",\"kind\":\"honey_binding\",\"repo\":\"%s\",\"layer\":\"%s\"},\"norm_label\":\"%s\",\"source_file\":\"%s\",\"source_location\":\"L%d\"}\n", \
                jesc(sid), jesc(sym), comm, jesc(repo), jesc(layer), jesc(tolower(sym)), jesc(rel_p), lno > n_out;
              add_edge(fid, sid, "defines", "define", rel_p, "L" lno);
            }
            n_defs++;
            d_sid[n_defs] = sid; d_sym[n_defs] = sym; d_pstr[n_defs] = "";
            d_rhs[n_defs] = rhs; d_rel[n_defs] = rel_p; d_lno[n_defs] = lno; d_fid[n_defs] = fid;
          }
        }
      } else if (lang == "bash") {
        # Bash function: foo() {
        if (match(raw, /^[ \t]*[A-Za-z_][A-Za-z0-9_]*[ \t]*\(\)[ \t]*\{/)) {
          bfn = substr(raw, 1, RLENGTH);
          gsub(/^[ \t]+|[ \t]*\(\)[ \t]*\{$/, "", bfn);
          bsid = "sh_fn_" clean_id(rel_p) "_" bfn;
          if (!(bsid in node_seen)) {
            node_seen[bsid] = 1;
            n_nodes++;
            printf "{\"id\":\"%s\",\"label\":\"%s()\",\"_callable\":true,\"_origin\":\"ast\",\"community\":%d,\"file_type\":\"code\",\"metadata\":{\"language\":\"bash\",\"kind\":\"bash_function\",\"repo\":\"%s\",\"layer\":\"%s\"},\"norm_label\":\"%s()\",\"source_file\":\"%s\",\"source_location\":\"L%d\"}\n", \
              jesc(bsid), jesc(bfn), comm, jesc(repo), jesc(layer), jesc(tolower(bfn)), jesc(rel_p), lno > n_out;
            add_edge(fid, bsid, "defines", "bash_def", rel_p, "L" lno);
          }
        }
        # Capture direct Honey symbol references in CLI wrappers (C1-C13 + HoneySwarm + HoneySpeak)
        if (raw ~ /(hs[itjsvnpcgefmwkx]|hlc|hws|hil|gwk|hsy|hin|hft|hcr|hdr|htr|hre|nsa|vkvak|todeva|fromany)_[A-Za-z0-9_]*/) {
          n_bash++;
          b_fid[n_bash] = fid; b_rel[n_bash] = rel_p; b_lno[n_bash] = lno; b_line[n_bash] = raw;
        }
      }
    }
    close(abs_p);
  }

  # Pass 2: Extract call & cross-file import edges from Honey definitions
  for (di = 1; di <= n_defs; di++) {
    sid = d_sid[di]; sym = d_sym[di]; rhs = d_rhs[di];
    rel_p = d_rel[di]; lno = d_lno[di]; fid = d_fid[di];
    delete loc_p;
    if (d_pstr[di] != "") {
      np = split(d_pstr[di], pa, /[^A-Za-z0-9_]+/);
      for (k = 1; k <= np; k++) if (pa[k] != "") loc_p[pa[k]] = 1;
    }
    nt = split(rhs, ta, /[^A-Za-z0-9_]+/);
    for (k = 1; k <= nt; k++) {
      id = ta[k];
      if (id == "" || id == sym || (id in loc_p) || (id in builtin)) continue;
      if (id in sym_id) {
        add_edge(sid, sym_id[id], "calls", "call", rel_p, "L" lno);
        if (sym_fid[id] != fid) {
          add_edge(fid, sym_fid[id], "imports_from", "import", rel_p, "L" lno);
        }
      }
    }
  }

  # Pass 3: Extract call edges from ask statements
  for (ai = 1; ai <= n_asks; ai++) {
    fid = a_fid[ai]; rel_p = a_rel[ai]; lno = a_lno[ai];
    nt = split(a_expr[ai], ta, /[^A-Za-z0-9_]+/);
    for (k = 1; k <= nt; k++) {
      id = ta[k];
      if (id == "" || (id in builtin)) continue;
      if (id in sym_id) {
        add_edge(fid, sym_id[id], "calls", "ask", rel_p, "L" lno);
        if (sym_fid[id] != fid) {
          add_edge(fid, sym_fid[id], "imports_from", "import", rel_p, "L" lno);
        }
      }
    }
  }

  # Pass 4: Bridge Bash CLI / MCP wrappers to Honey symbols they invoke
  for (bi = 1; bi <= n_bash; bi++) {
    fid = b_fid[bi]; rel_p = b_rel[bi]; lno = b_lno[bi];
    nt = split(b_line[bi], ta, /[^A-Za-z0-9_]+/);
    for (k = 1; k <= nt; k++) {
      id = ta[k];
      if (length(id) < 5 || (id in builtin)) continue;
      if (id in sym_id) {
        add_edge(fid, sym_id[id], "calls", "cli_dispatch", rel_p, "L" lno);
        if (sym_fid[id] != fid) {
          add_edge(fid, sym_fid[id], "imports_from", "cli_uses", rel_p, "L" lno);
        }
      }
    }
  }

  close(n_out); close(l_out);
  printf "files=%d nodes=%d edges=%d defs=%d asks=%d\n", n_files, n_nodes, n_edges, n_defs, n_asks > s_out;
  close(s_out);
}
' "$MANIFEST"

# Assemble valid Graphify v1 node-link JSON via jq (streaming slurp, 0 Python!)
jq -n \
  --arg commit "$COMMIT_SHA" \
  --slurpfile nodes "$NODES_ND" \
  --slurpfile links "$LINKS_ND" \
  '{
    directed: false,
    multigraph: false,
    built_at_commit: $commit,
    graph: {
      schema_version: 1,
      graphify_version: "0.9.129",
      ecosystem: "honeyspeak+honeyspeakc+honeyswarm"
    },
    nodes: $nodes,
    links: $links,
    hyperedges: []
  }' > "${OUT_JSON}.tmp"
mv "${OUT_JSON}.tmp" "$OUT_JSON"

SZ="$(stat -c '%s' "$OUT_JSON")"
ST="$(cat "$STATS_OUT")"
echo "GRAPHIFY_BUILT_OK: out=$OUT_JSON bytes=$SZ commit=${COMMIT_SHA:0:7} $ST"
