#!/usr/bin/env bash
# HoneySpeakC v0.8.0 Zero-Slow-Stepping Linearity Auditor (`audit_stepping.sh`)
# 100% Pure HoneySpeak (`out/hsc_audit_stepping.elf`) + POSIX Bash + LC_ALL=C awk + stock Honey V1 (`~/bin/hny`).
# ZERO Python, ZERO Rust, ZERO C, ZERO JavaScript.
#
# Usage:
#   ./audit_stepping.sh [--strict] [--json] [--c7-check] [--ecosystem] [TARGET_DIR_OR_FILE...]
#
# Default target when omitted: /home/kingchipo/AGDEV/honeyspeakc/src
# --ecosystem audits all 3 layers read-only:
#   1. Layer 1 (honeyspeak, read-only): /home/kingchipo/AGDEV/honeyspeak/src
#   2. Layer 2 (honeyspeakc):           /home/kingchipo/AGDEV/honeyspeakc/src
#   3. Layer 3 (HoneySwarm, read-only): /home/kingchipo/AGDEV/HoneySwarm/src

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
HS_SRC="${HONEYSPEAK_SRC:-/home/kingchipo/AGDEV/honeyspeak/src}"
HSC_SRC="${HONEYSPEAKC_SRC:-$ROOT/src}"
HSW_SRC="${HONEYSWARM_SRC:-/home/kingchipo/AGDEV/HoneySwarm/src}"

STRICT=0
JSON=0
C7_CHECK=1
C7_REQUIRED=0
ECOSYSTEM=0
TARGETS=()

usage() {
  cat <<'EOF'
Usage: ./audit_stepping.sh [--strict] [--json] [--c7-check] [--ecosystem] [TARGET_DIR_OR_FILE...]

Options:
  --strict       Exit 1 if unlabelled_until > 0 (or C7 verification fails); else exit 0.
  --json         Emit valid JSON with per-layer, per-file counts, samples, and totals.
  --c7-check     Run & require HoneySpeakC Layer C7 (src/hsc_ir.hny + src/hsc_parser.hny)
                 pure-HoneySpeak linearity classifier verification via ~/bin/hny (enabled by default).
  --no-c7-check  Skip Layer C7 runtime self-verification.
  --ecosystem    Audit all 3 ecosystem layers read-only (honeyspeak/src, honeyspeakc/src, HoneySwarm/src).
  -h, --help     Show this help message.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --strict)       STRICT=1; shift ;;
    --json)         JSON=1; shift ;;
    --c7-check)     C7_CHECK=1; C7_REQUIRED=1; shift ;;
    --no-c7-check)  C7_CHECK=0; C7_REQUIRED=0; shift ;;
    --ecosystem)    ECOSYSTEM=1; shift ;;
    -h|--help)      usage; exit 0 ;;
    --)             shift; while [[ $# -gt 0 ]]; do TARGETS+=("$1"); shift; done ;;
    -*)             echo "audit_stepping.sh: unknown flag: $1" >&2; exit 2 ;;
    *)              TARGETS+=("$1"); shift ;;
  esac
done

if (( ECOSYSTEM == 0 && ${#TARGETS[@]} == 0 )); then
  TARGETS=("$HSC_SRC")
fi

TMPD="$(mktemp -d "/tmp/hsc_step_audit_${$}_XXXXXX")"
trap 'rm -rf "${TMPD:-}"' EXIT

LAYERS_TSV="$TMPD/layers.tsv"
MANIFEST_TSV="$TMPD/manifest.tsv"
UNLAB_FILE="$TMPD/unlab.count"
: > "$LAYERS_TSV"
: > "$MANIFEST_TSV"

add_target_layer() {
  local lkey="$1" tpath="$2" ro="$3"
  printf '%s\t%s\t%s\n' "$lkey" "$tpath" "$ro" >> "$LAYERS_TSV"
  if [[ -d "$tpath" ]]; then
    while IFS= read -r f; do
      [[ -n "$f" ]] || continue
      printf '%s\t%s\t%s\t%s\n' "$lkey" "$tpath" "$ro" "$f" >> "$MANIFEST_TSV"
    done < <(find "$tpath" -type f -name '*.hny' ! -path '*/_to_delete/*' | LC_ALL=C sort)
  elif [[ -f "$tpath" ]]; then
    printf '%s\t%s\t%s\t%s\n' "$lkey" "$tpath" "$ro" "$tpath" >> "$MANIFEST_TSV"
  else
    echo "audit_stepping.sh: target not found: $tpath" >&2
    exit 2
  fi
}

if (( ECOSYSTEM == 1 )); then
  add_target_layer "layer1_honeyspeak" "$HS_SRC" "true"
  add_target_layer "layer2_honeyspeakc" "$HSC_SRC" "false"
  add_target_layer "layer3_honeyswarm" "$HSW_SRC" "true"
fi

if (( ${#TARGETS[@]} > 0 )); then
  tidx=0
  for t in "${TARGETS[@]}"; do
    tidx=$((tidx + 1))
    if (( ECOSYSTEM == 0 && ${#TARGETS[@]} == 1 )); then
      lkey="target"
    else
      lkey="target_${tidx}"
    fi
    add_target_layer "$lkey" "$t" "false"
  done
fi

# Verify HoneySpeakC Layer C7 (`src/hsc_ir.hny` + `src/hsc_parser.hny`) pure-HoneySpeak classifier via ~/bin/hny
C7_VERIFIED=0
if (( C7_CHECK == 1 )); then
  if [[ -x "$HNY" && -f "$ROOT/src/hsc_ir.hny" && -f "$ROOT/src/hsc_parser.hny" ]]; then
    C7_PROG="$TMPD/c7_verify.hny"
    cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_parser.hny" > "$C7_PROG"
    cat >> "$C7_PROG" <<'EOF'

-- audit_stepping.sh C7 pure-HoneySpeak linearity classifier cross-check
c7a_s_alg = "f(x) = (3 * x + 5) mod 997"
c7a_s_lj  = "beam(u) = 3 * u + 5 * along(u, 0) -- w=64 m=65537 after 1000000000000 seed=7"
c7a_s_hc  = "dp(u) = zero(u - 45) * zero(along(u, 0) - 45)"
c7a_s_bad = "walk(x) = until(step(x), done)"
c7a_s_tc1 = "walk(x) = until(step(x), done) -- choice step: bounded scan"
c7a_s_tc2 = "walk(x) = until(step(x), done) -- no jump step: nonlinear"
c7a_s_bir = "लङ्घनम् w=64 m=997 until(step(x), done)"

c7a_ok_roads = (hsp_classify_rule(c7a_s_alg) == HSP_ROAD_PURE_ALGEBRA) * hsp_is_step_clean(c7a_s_alg) * (hsp_classify_rule(c7a_s_lj) == HSP_ROAD_LINEAR_JUMP) * hsp_is_step_clean(c7a_s_lj) * (hsp_classify_rule(c7a_s_hc) == HSP_ROAD_HOLDING_CHOICE) * hsp_is_step_clean(c7a_s_hc) * (hsp_classify_rule(c7a_s_bad) == HSP_ROAD_UNLABELLED_STEP) * (1 - hsp_is_step_clean(c7a_s_bad)) * (hsp_classify_rule(c7a_s_tc1) == HSP_ROAD_TAGGED_STEP) * hsp_is_step_clean(c7a_s_tc1) * (hsp_classify_rule(c7a_s_tc2) == HSP_ROAD_TAGGED_STEP) * hsp_is_step_clean(c7a_s_tc2)
c7a_ok_ir = hsi_ir_valid(hsp_parse_ir(c7a_s_lj)) * (1 - hsi_ir_valid(hsp_parse_ir(c7a_s_bir)))
ask c7a_ok_roads * c7a_ok_ir
EOF
    if "$HNY" run "$C7_PROG" --values >"$TMPD/c7.out" 2>"$TMPD/c7.err"; then
      c7_val="$(tr -d '[:space:]' < "$TMPD/c7.out")"
      if [[ "$c7_val" == "1" ]] && ! grep -qiE 'a wall|a choice|refused|error' "$TMPD/c7.out" "$TMPD/c7.err"; then
        C7_VERIFIED=1
      fi
    fi
  fi
fi

# Fast self-hosted native stepping scanner (`out/hsc_audit_stepping.elf`, compiled from `progs/audit_stepping.hny`).
# Falls back cleanly to reference AWK scanner during bootstrap or when `HSC_AUDIT_ENGINE=awk`.
NATIVE_TSV=""
AUDIT_BIN="${HSC_AUDIT_BIN:-$ROOT/out/hsc_audit_stepping.elf}"
if [[ "${HSC_AUDIT_ENGINE:-auto}" != "awk" && -x "$AUDIT_BIN" && -s "$MANIFEST_TSV" ]]; then
  LC_ALL=C awk -F'\t' '!seen[$4]++ { print $4 }' "$MANIFEST_TSV" > "$TMPD/paths.txt"
  if "$AUDIT_BIN" --manifest "$TMPD/paths.txt" "$TMPD/native_scan.tsv" >/dev/null 2>&1 && [[ -s "$TMPD/native_scan.tsv" ]]; then
    NATIVE_TSV="$TMPD/native_scan.tsv"
  fi
fi

# Deterministic portable POSIX awk (mawk-safe) zero-slow-stepping scanner & formatter
LC_ALL=C awk -F'\t' \
  -v json_mode="$JSON" \
  -v eco_mode="$ECOSYSTEM" \
  -v c7_verified="$C7_VERIFIED" \
  -v unlab_file="$UNLAB_FILE" \
  -v layers_tsv="$LAYERS_TSV" \
  -v native_tsv="$NATIVE_TSV" '
function jesc(s) {
  gsub(/\\/, "\\\\", s);
  gsub(/"/, "\\\"", s);
  gsub(/\t/, "\\t", s);
  gsub(/\r/, "", s);
  gsub(/\n/, "\\n", s);
  return s;
}
function split_line(raw,   n, i, ch, in_str, code, comm) {
  n = length(raw);
  in_str = 0;
  code = "";
  comm = "";
  for (i = 1; i <= n; i++) {
    ch = substr(raw, i, 1);
    if (in_str) {
      if (ch == "\"") in_str = 0;
      code = code " ";
    } else {
      if (ch == "\"") {
        in_str = 1;
        code = code " ";
      } else if (ch == "-" && i < n && substr(raw, i + 1, 1) == "-") {
        comm = substr(raw, i);
        break;
      } else {
        code = code ch;
      }
    }
  }
  L_CODE = code;
  L_COMM = comm;
}
function is_tag_comment(c) {
  return (c ~ /--[ \t]*(choice|no jump)([^A-Za-z0-9_-]|$)/);
}
function pct(tagged, total) {
  if (total <= 0) return 100.0;
  return (tagged * 100.0) / total;
}
function scan_file(li, fpath,   raw, lno, prev_tag, is_def, sym, lhs, eqp, f_defs, f_until, f_tagged, f_unlab, fi, sample, ui) {
  if (native_tsv != "" && (fpath in nf_defs)) {
    f_defs   = nf_defs[fpath];
    f_until  = nf_until[fpath];
    f_tagged = nf_tagged[fpath];
    f_unlab  = nf_unlab[fpath];
    for (ui = 1; ui <= nf_ucnt[fpath]; ui++) {
      sample = nf_usamp[fpath, ui];
      if (l_nsamp[li] < 10) {
        l_nsamp[li]++;
        l_samp[li, l_nsamp[li]] = sample;
      }
      if (g_nsamp < 10) {
        g_nsamp++;
        g_samp[g_nsamp] = sample;
      }
    }
  } else {
  f_defs = 0; f_until = 0; f_tagged = 0; f_unlab = 0;
  prev_tag = 0;
  lno = 0;
  while ((getline raw < fpath) > 0) {
    lno++;
    sub(/\r$/, "", raw);
    split_line(raw);

    # Comment-only or blank line
    if (L_CODE ~ /^[ \t]*$/) {
      if (L_COMM != "" && is_tag_comment(L_COMM)) {
        prev_tag = 1;
      }
      continue;
    }

    # Code line: extract top-level definition symbol if present
    is_def = 0;
    sym = "<expr>";
    if (match(L_CODE, /^[ \t]*[A-Za-z][A-Za-z0-9_]*[ \t]*\([^)]*\)[ \t]*=/)) {
      lhs = substr(L_CODE, 1, RLENGTH - 1);
      sym = lhs;
      sub(/^[ \t]+/, "", sym);
      sub(/[ \t]*\(.*/, "", sym);
      if (!(sym in kw)) is_def = 1;
    } else if (match(L_CODE, /^[ \t]*[A-Za-z][A-Za-z0-9_]*[ \t]*=[^=]/)) {
      eqp = index(L_CODE, "=");
      sym = substr(L_CODE, 1, eqp - 1);
      gsub(/^[ \t]+|[ \t]+$/, "", sym);
      if (!(sym in kw)) is_def = 1;
    }

    if (is_def) {
      f_defs++;
    }

    # Strict word-boundary until( match on comment- & string-stripped code
    if (L_CODE ~ /(^|[^A-Za-z0-9_])until[ \t]*\(/) {
      f_until++;
      if (is_tag_comment(L_COMM) || prev_tag) {
        f_tagged++;
      } else {
        f_unlab++;
        sample = fpath ":" lno ": " sym;
        if (l_nsamp[li] < 10) {
          l_nsamp[li]++;
          l_samp[li, l_nsamp[li]] = sample;
        }
        if (g_nsamp < 10) {
          g_nsamp++;
          g_samp[g_nsamp] = sample;
        }
      }
    }

    # Reset immediately-preceding tag state after every code line (strict 1-to-1 discipline)
    prev_tag = 0;
  }
  close(fpath);
  }

  l_files[li]++;
  fi = l_files[li];
  lf_path[li, fi]   = fpath;
  lf_defs[li, fi]   = f_defs;
  lf_until[li, fi]  = f_until;
  lf_tagged[li, fi] = f_tagged;
  lf_unlab[li, fi]  = f_unlab;

  l_defs[li]   += f_defs;
  l_until[li]  += f_until;
  l_tagged[li] += f_tagged;
  l_unlab[li]  += f_unlab;

  tot_files++;
  tot_defs   += f_defs;
  tot_until  += f_until;
  tot_tagged += f_tagged;
  tot_unlab  += f_unlab;
}
BEGIN {
  kws = "ask supply flow state crystal number know plant file";
  nk = split(kws, ka, " ");
  for (i = 1; i <= nk; i++) kw[ka[i]] = 1;

  n_layers = 0;
  while ((getline lrow < layers_tsv) > 0) {
    split(lrow, lp, "\t");
    n_layers++;
    l_key[n_layers]    = lp[1];
    l_target[n_layers] = lp[2];
    l_ro[n_layers]     = lp[3];
    l_idx[lp[1]]       = n_layers;
    l_files[n_layers]  = 0;
    l_defs[n_layers]   = 0;
    l_until[n_layers]  = 0;
    l_tagged[n_layers] = 0;
    l_unlab[n_layers]  = 0;
    l_nsamp[n_layers]  = 0;
  }
  close(layers_tsv);

  tot_files = 0; tot_defs = 0; tot_until = 0; tot_tagged = 0; tot_unlab = 0;
  g_nsamp = 0;

  if (native_tsv != "") {
    while ((getline nrow < native_tsv) > 0) {
      split(nrow, np, "\t");
      if (np[1] == "STEP_FILE") {
        nf_defs[np[2]]   = np[3] + 0;
        nf_until[np[2]]  = np[4] + 0;
        nf_tagged[np[2]] = np[5] + 0;
        nf_unlab[np[2]]  = np[6] + 0;
        nf_ucnt[np[2]]   = 0;
      } else if (np[1] == "STEP_UNLAB") {
        ufp = np[2];
        sub(/:[0-9]+: .*$/, "", ufp);
        nf_ucnt[ufp]++;
        nf_usamp[ufp, nf_ucnt[ufp]] = np[2];
      }
    }
    close(native_tsv);
  }
}
{
  lkey = $1; fpath = $4;
  if (lkey in l_idx) {
    scan_file(l_idx[lkey], fpath);
  }
}
END {
  printf "%d\n", tot_unlab > unlab_file;
  close(unlab_file);

  g_status = (tot_unlab == 0 ? "CLEAN" : "DEBT");
  g_pct = pct(tot_tagged, tot_until);

  if (json_mode + 0 == 1) {
    printf "{\n";
    printf "  \"tool\": \"honeyspeakc-audit-stepping\",\n";
    printf "  \"version\": \"v0.8.0\",\n";
    printf "  \"mode\": \"%s\",\n", (eco_mode + 0 == 1 ? "ecosystem" : "target");
    printf "  \"c7_verified\": %d,\n", c7_verified + 0;
    printf "  \"status\": \"%s\",\n", g_status;
    printf "  \"totals\": {\n";
    printf "    \"files\": %d,\n", tot_files;
    printf "    \"total_defs\": %d,\n", tot_defs;
    printf "    \"total_until\": %d,\n", tot_until;
    printf "    \"tagged_until\": %d,\n", tot_tagged;
    printf "    \"unlabelled_until\": %d,\n", tot_unlab;
    printf "    \"clean_pct\": %.1f\n", g_pct;
    printf "  },\n";
    printf "  \"layers\": [\n";
    for (li = 1; li <= n_layers; li++) {
      lst = (l_unlab[li] == 0 ? "CLEAN" : "DEBT");
      lpct = pct(l_tagged[li], l_until[li]);
      printf "    {\n";
      printf "      \"layer\": \"%s\",\n", jesc(l_key[li]);
      printf "      \"target\": \"%s\",\n", jesc(l_target[li]);
      printf "      \"read_only\": %s,\n", (l_ro[li] == "true" ? "true" : "false");
      printf "      \"status\": \"%s\",\n", lst;
      printf "      \"files\": %d,\n", l_files[li];
      printf "      \"total_defs\": %d,\n", l_defs[li];
      printf "      \"total_until\": %d,\n", l_until[li];
      printf "      \"tagged_until\": %d,\n", l_tagged[li];
      printf "      \"unlabelled_until\": %d,\n", l_unlab[li];
      printf "      \"clean_pct\": %.1f,\n", lpct;
      printf "      \"unlabelled_samples\": [";
      for (si = 1; si <= l_nsamp[li]; si++) {
        printf "%s\"%s\"", (si > 1 ? ", " : ""), jesc(l_samp[li, si]);
      }
      printf "],\n";
      printf "      \"file_details\": [\n";
      for (fi = 1; fi <= l_files[li]; fi++) {
        fpct = pct(lf_tagged[li, fi], lf_until[li, fi]);
        printf "        {\"file\":\"%s\",\"defs\":%d,\"total_until\":%d,\"tagged_until\":%d,\"unlabelled_until\":%d,\"clean_pct\":%.1f}%s\n", \
          jesc(lf_path[li, fi]), lf_defs[li, fi], lf_until[li, fi], lf_tagged[li, fi], lf_unlab[li, fi], fpct, (fi < l_files[li] ? "," : "");
      }
      printf "      ]\n";
      printf "    }%s\n", (li < n_layers ? "," : "");
    }
    printf "  ],\n";
    printf "  \"unlabelled_samples\": [";
    for (si = 1; si <= g_nsamp; si++) {
      printf "%s\"%s\"", (si > 1 ? ", " : ""), jesc(g_samp[si]);
    }
    printf "]\n";
    printf "}\n";
  } else {
    if (eco_mode + 0 == 1 || n_layers > 1) {
      for (li = 1; li <= n_layers; li++) {
        lst = (l_unlab[li] == 0 ? "CLEAN" : "DEBT");
        lpct = pct(l_tagged[li], l_until[li]);
        ro_lbl = (l_ro[li] == "true" ? " (read-only)" : "");
        printf "LAYER %s%s: files=%d defs=%d total_until=%d tagged_until=%d unlabelled_until=%d clean_pct=%.1f%% status=%s\n", \
          l_key[li], ro_lbl, l_files[li], l_defs[li], l_until[li], l_tagged[li], l_unlab[li], lpct, lst;
      }
    }
    for (si = 1; si <= g_nsamp; si++) {
      printf "UNLABELLED: %s\n", g_samp[si];
    }
    printf "STEPPING_AUDIT: files=%d defs=%d total_until=%d tagged_until=%d unlabelled_until=%d c7_verified=%d status=%s\n", \
      tot_files, tot_defs, tot_until, tot_tagged, tot_unlab, c7_verified + 0, g_status;
  }
}
' "$MANIFEST_TSV"

UNLABELLED_TOTAL="$(cat "$UNLAB_FILE")"

if (( C7_REQUIRED == 1 && C7_VERIFIED != 1 )); then
  exit 1
fi
if (( STRICT == 1 )); then
  if (( UNLABELLED_TOTAL > 0 )) || (( C7_CHECK == 1 && C7_VERIFIED != 1 )); then
    exit 1
  fi
fi
exit 0
