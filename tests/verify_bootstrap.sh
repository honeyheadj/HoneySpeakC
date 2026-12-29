#!/usr/bin/env bash
# HoneySpeakC v1.3.0 Single-Source Self-Hosting 3-Stage Bootstrap (`C1+C5+C14+C15`),
# 81-Routine HNY64 Runtime (Self-Tail-Call Optimization TCO, Exact Power-of-2 `div`/`mod` Strength Reduction,
# Persistent 7-Worker Multi-Arity `SYS_clone`+`SYS_futex` Thread Pool, `sign`/`divisors`/`digital_root` + 1D `kind=3` `rule after`,
# Bilingual `यदि...तर्हि...अन्यथा` + 11 Sanskrit Builtin Aliases, Inline x86-64 Fast Paths, Arbitrary-Precision BigInt `ratio`/`quotients`/`convergents`,
# Native `whole()` CRT, 2D Placed Holdings square(2)/hexagonal(2), along/here/zero/lift/file/[a..b], O(N^3 log T) 2D Linear Matrix Jumps, BigInt, bytes(val,n), HE-NLM-02, Tuples), Silicon, Witness, Graphify & Layers 1-12 Verifier
# File: /home/kingchipo/AGDEV/honeyspeakc/tests/verify_bootstrap.sh
# 100% Pure Bash + POSIX awk + Pure-HoneySpeak native ELFs (0 Rust/C/C++/LLVM/Python/JS).
# Usage: ./tests/verify_bootstrap.sh [--rebuild-stage0]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
HS_ROOT="${HONEYSPEAK_ROOT:-/home/kingchipo/AGDEV/honeyspeak}"
HSW_ROOT="${HONEYSWARM_ROOT:-/home/kingchipo/AGDEV/HoneySwarm}"
SNAP_CLI="${HSC_STAGE0_CLI:-$ROOT/honeyspeakc.sh}"
SEED_ELF="${HSC_STAGE0_ELF:-/tmp/hsc_v090_seed.elf}"

REBUILD_S0=0
if [[ "${1:-}" == "--rebuild-stage0" ]]; then
  REBUILD_S0=1
fi

TMPD="$(mktemp -d "/tmp/hsc_v10_verify_${$}_XXXXXX")"
trap 'rm -rf "${TMPD:-}"' EXIT

die() { echo "BOOTSTRAP_VERIFY_FAIL: $*" >&2; exit 1; }
now_ms() { date +%s%3N; }

OUT_DIR="${HSC_OUT_DIR:-$ROOT/out}"
SEED_BIN="${HSC_SEED_ELF:-$ROOT/out/hsc_compile.elf}"
S1="$OUT_DIR/hsc_compile_s1.elf"
S2="$OUT_DIR/hsc_compile_s2.elf"
S3="$OUT_DIR/hsc_compile_s3.elf"
FINAL="$OUT_DIR/hsc_compile.elf"
CLI_DRV="$ROOT/progs/hsc_compile_cli.hny"

echo "=== [1/19] Pre-Run Prediction Sheets (23, 25, 27-38) & Zero-Slow-Stepping Audit ==="
(cd "$ROOT" && sha256sum -c tests/23_self_host_bootstrap.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/25_self_host_v080_full.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/27_v090_gcd_witness_graphify.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/28_v100_bigint_native_silicon.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/29_v110_single_source_2d_holdings.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/30_v120_fast_bigint_ratio_whole_mt.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/31_v130_tco_pool_nt_bilingual.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/32_c16_desugar_diag.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/33_c17_unified_silicon.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/34_c18_runtime_talk_arena.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/35_c19_epistemic_sovereignty.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/36_c16_module_linker.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/37_c18_general_talk_server.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/38_c20_native_epistemic_codegen.pred.sha256)
for sp in "$CLI_DRV" "$ROOT/progs/treeshaker.hny" "$ROOT/progs/graphify.hny" "$ROOT/progs/hsc_silicon_cli.hny" "$ROOT/progs/hsc_desugar_cli.hny" "$ROOT/progs/hsc_unified_silicon_cli.hny" "$ROOT/progs/hsc_talk_demo.hny" "$ROOT/progs/hsc_talk_compile_cli.hny" "$ROOT/progs/hsc_check_cli.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" "$ROOT/src/hsc_desugar.hny" "$ROOT/src/hsc_unified_silicon.hny" "$ROOT/src/hsc_epistemic_engine.hny"; do
  SA_OUT="$("$ROOT/audit_stepping.sh" --strict --c7-check "$sp")"
  echo "$SA_OUT"
  grep -q 'unlabelled_until=0 c7_verified=1 status=CLEAN' <<< "$SA_OUT" || die "stepping audit not CLEAN: $sp"
done

echo "=== [2/19] Single-Source Stage 0 -> Stage 1 -> Stage 2 -> Stage 3 Fixed-Point Bootstrap (C1+C5+C14+C18+C20+C15) ==="
mkdir -p "$OUT_DIR"
cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" "$CLI_DRV" > "$TMPD/ss_raw.hny"
PROG="$TMPD/ss_prog.hny"
if [[ -x "$ROOT/out/hsc_treeshake.elf" ]]; then
  "$ROOT/out/hsc_treeshake.elf" "$TMPD/ss_raw.hny" 'hcc_main' "$PROG" "$TMPD/ss.st" >/dev/null
else
  "$ROOT/honeyspeakc.sh" treeshake "$TMPD/ss_raw.hny" 'hcc_main' -o "$PROG" >/dev/null
fi
sed -i '/^ask /d' "$PROG"
grep -E '^ask ' "$CLI_DRV" >> "$PROG"

if (( REBUILD_S0 == 1 )) || [[ ! -x "$S1" ]]; then
  t0="$(now_ms)"
  if [[ -x "$SEED_BIN" ]]; then
    S0_MSG="$("$SEED_BIN" "$PROG" "$S1" 1)"
    chmod +x "$S1"
    grep -q '^COMPILE_OK ' <<< "$S0_MSG" || die "Seed Stage0->S1 failed: $S0_MSG"
    t1="$(now_ms)"
    echo "STAGE0_SEED_TO_S1: $S0_MSG seed=$SEED_BIN elapsed_ms=$((t1 - t0))"
  elif [[ -x "$FINAL" ]]; then
    S0_MSG="$("$FINAL" "$PROG" "$S1" 1)"
    chmod +x "$S1"
    grep -q '^COMPILE_OK ' <<< "$S0_MSG" || die "Seed Stage0->S1 failed: $S0_MSG"
    t1="$(now_ms)"
    echo "STAGE0_SEED_TO_S1: $S0_MSG seed=$FINAL elapsed_ms=$((t1 - t0))"
  else
    [[ -x "$SNAP_CLI" ]] || die "Stage-0 CLI not found: $SNAP_CLI"
    HSC_COMPILE_ENGINE=hny "$SNAP_CLI" compile "$PROG" --allow-until -o "$S1"
    t1="$(now_ms)"
    echo "STAGE0_HNY_TO_S1_MS=$((t1 - t0)) bytes=$(stat -c '%s' "$S1")"
  fi
else
  echo "STAGE0_S1_REUSED: path=$S1 bytes=$(stat -c '%s' "$S1") sha256=$(sha256sum "$S1" | awk '{print $1}')"
fi

t0="$(now_ms)"
S2_MSG="$("$S1" "$PROG" "$S2" 1)"
t1="$(now_ms)"
chmod +x "$S2"
S1_TO_2_MS=$((t1 - t0))
grep -q '^COMPILE_OK ' <<< "$S2_MSG" || die "Stage 1->2 bad output: $S2_MSG"
echo "STAGE1_TO_S2: $S2_MSG elapsed_ms=$S1_TO_2_MS"

t0="$(now_ms)"
S3_MSG="$("$S2" "$PROG" "$S3" 1)"
t1="$(now_ms)"
chmod +x "$S3"
S2_TO_3_MS=$((t1 - t0))
grep -q '^COMPILE_OK ' <<< "$S3_MSG" || die "Stage 2->3 bad output: $S3_MSG"
echo "STAGE2_TO_S3: $S3_MSG elapsed_ms=$S2_TO_3_MS"

SHA1="$(sha256sum "$S1" | awk '{print $1}')"
SHA2="$(sha256sum "$S2" | awk '{print $1}')"
SHA3="$(sha256sum "$S3" | awk '{print $1}')"
SZ1="$(stat -c '%s' "$S1")"
SZ2="$(stat -c '%s' "$S2")"
SZ3="$(stat -c '%s' "$S3")"
echo "SHA256_S1=$SHA1 ($SZ1 B)"
echo "SHA256_S2=$SHA2 ($SZ2 B)"
echo "SHA256_S3=$SHA3 ($SZ3 B)"
[[ "$SHA2" == "$SHA3" ]] || die "FIXED POINT BROKEN: SHA256(S2) != SHA256(S3)!"
cp -f "$S2" "$FINAL"
chmod +x "$FINAL"
readelf -h -l "$FINAL" | grep -q 'X86-64' || die "readelf X86-64 check failed"
readelf -h "$FINAL" | grep -q '0x400078' || die "readelf entry point 0x400078 check failed"
echo "[OK] TRUE 3-STAGE BOOTSTRAP FIXED POINT PROVEN: SHA-256(S2) == SHA-256(S3) == $SHA2 ($SZ2 B, S1->S2=${S1_TO_2_MS}ms, S2->S3=${S2_TO_3_MS}ms)"

echo "=== [3/19] Target 1: Native Compilation of progs/treeshaker.hny & 5 MiB Unified Bundle SHA-256 ==="
t0="$(now_ms)"
TS_CMSG="$("$FINAL" "$ROOT/progs/treeshaker.hny" "$TMPD/ts_nat.elf" 0)"
t1="$(now_ms)"
chmod +x "$TMPD/ts_nat.elf"
TS_CMP_MS=$((t1 - t0))
echo "TREESHAKER_COMPILE: $TS_CMSG elapsed_ms=$TS_CMP_MS"

awk_shake() {
  local bundle="$1" entry="$2" outf="$3" statf="$4"
  LC_ALL=C awk -v ENTRY="$entry" -v STATS="$statf" '
    function strip_sc(s, out, q) {
      out = ""
      while (match(s, /"|--/)) {
        if (substr(s, RSTART, 2) == "--") { out = out substr(s, 1, RSTART - 1); s = ""; break }
        out = out substr(s, 1, RSTART - 1) " "
        s = substr(s, RSTART + 1); q = index(s, "\"")
        if (q > 0) { s = substr(s, q + 1) } else { s = ""; break }
      }
      return out s
    }
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    {
      raw = $0; sub(/\r$/, "", raw)
      if (raw ~ /^[ \t]*$/) next
      if (raw ~ /^[ \t]*--/) {
        if (raw ~ /^[ \t]*--[ \t]*(choice|no jump)[ \t]+[A-Za-z_][A-Za-z0-9_]*[ \t]*:/) {
          c = raw; sub(/^[ \t]*--[ \t]*(choice|no jump)[ \t]+/, "", c); sub(/[ \t]*:.*$/, "", c)
          if (c != "" && !(c in choice_cmt)) choice_cmt[c] = raw
        }
        next
      }
      if (raw ~ /^[ \t]*supply[ \t]+/) {
        if (!(raw in sup_seen)) { sup_seen[raw] = 1; supplies[++nsup] = raw }
        next
      }
      if (raw ~ /^[ \t]*ask[ \t]+/) next
      eq = index(raw, "="); if (eq <= 1) next; if (substr(raw, eq + 1, 1) == "=") next
      lhs = trim(substr(raw, 1, eq - 1))
      if (lhs ~ /^[A-Za-z_][A-Za-z0-9_]*([ \t]*\([^)]*\))?$/) {
        name = lhs; sub(/[ \t]*\(.*$/, "", name)
        if (!(name in def_raw)) { def_order[++ndef] = name; def_raw[name] = raw }
      }
    }
    END {
      qhead = 0; qtail = 0; eclean = strip_sc(ENTRY); gsub(/[^A-Za-z0-9_]+/, " ", eclean)
      ne = split(eclean, etoks, " ")
      for (i = 1; i <= ne; i++) { tok = etoks[i]; if (tok != "" && (tok in def_raw) && !(tok in seen)) { seen[tok] = 1; q[++qtail] = tok } }
      while (qhead < qtail) {
        cur = q[++qhead]; line = def_raw[cur]; eq = index(line, "="); lhs = trim(substr(line, 1, eq - 1)); rhs = substr(line, eq + 1)
        delete local_p; lp = index(lhs, "(")
        if (lp > 0) {
          pstr = substr(lhs, lp + 1); sub(/\)[ \t]*$/, "", pstr); gsub(/[^A-Za-z0-9_]+/, " ", pstr)
          np = split(pstr, plist, " "); for (j = 1; j <= np; j++) if (plist[j] != "") local_p[plist[j]] = 1
        }
        rclean = strip_sc(rhs); gsub(/[^A-Za-z0-9_]+/, " ", rclean); nr = split(rclean, rtoks, " ")
        for (j = 1; j <= nr; j++) { tok = rtoks[j]; if (tok != "" && !(tok in local_p) && (tok in def_raw) && !(tok in seen)) { seen[tok] = 1; q[++qtail] = tok } }
      }
      for (i = 1; i <= nsup; i++) print supplies[i]
      out_defs = 0
      for (i = 1; i <= ndef; i++) {
        name = def_order[i]
        if (name in seen) { if (name in choice_cmt) print choice_cmt[name]; print def_raw[name]; out_defs++ }
      }
      print "ask " ENTRY
      printf "%d %d\n", ndef, out_defs > STATS; close(STATS)
    }
  ' "$bundle" > "$outf"
}

SWARM_BUNDLE="$(ls -1 "$HSW_ROOT"/state/compiled/swarm[0-9]*.hny 2>/dev/null | sort -V | tail -n 1 || true)"
[[ -f "$SWARM_BUNDLE" ]] || die "unified HoneySwarm bundle not found under $HSW_ROOT/state/compiled/"
cat "$SWARM_BUNDLE" "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" > "$TMPD/u5m.hny"
U5M_SZ="$(stat -c '%s' "$TMPD/u5m.hny")"
E5='[todeva(jn(fromany("इति"), fromany("अपि"), 1)), hsb_cmd_id_v6("यन्त्रसंकलकः"), hcr_term_id("वाहकः")]'
awk_shake "$TMPD/u5m.hny" "$E5" "$TMPD/ts_awk.hny" "$TMPD/ts_awk.st"
t0="$(now_ms)"
"$TMPD/ts_nat.elf" "$TMPD/u5m.hny" "$E5" "$TMPD/ts_nat.hny" "$TMPD/ts_nat.st" >/dev/null
t1="$(now_ms)"
TS_RUN_MS=$((t1 - t0))
cmp -s "$TMPD/ts_awk.hny" "$TMPD/ts_nat.hny" || die "native treeshaker output != AWK on 5 MiB bundle"
cmp -s "$TMPD/ts_awk.st" "$TMPD/ts_nat.st" || die "native treeshaker stats != AWK on 5 MiB bundle"
echo "[OK] Target 1 treeshaker.hny compiled in ${TS_CMP_MS}ms; shook ${U5M_SZ} B bundle in ${TS_RUN_MS}ms; SHA-256=$(sha256sum "$TMPD/ts_nat.hny" | awk '{print $1}') stats=($(tr -d '\n' < "$TMPD/ts_nat.st")) == AWK"

# Build unified 46-library HoneySpeak bundle once for Layers 1-12 tests
HS46_LIST=()
while IFS= read -r _l; do
  [[ -z "$_l" || "$_l" == \#* ]] && continue
  HS46_LIST+=("$HS_ROOT/$_l")
done < "$HS_ROOT/libs.list"
cat "${HS46_LIST[@]}" > "$TMPD/hs46.hny"

echo "=== [4/19] Target 2: Layer 1 Unmodified core.hny External Sandhi (78 defs, 5 families + chk64 wall=3) ==="
SANDHI_ENTRY='text([todeva(jn(fromany(arg_str(1)), fromany(arg_str(2)), 1)), text(9), toiast(jn(fromany(arg_str(1)), fromany(arg_str(2)), 1))])'
"$TMPD/ts_nat.elf" "$HS_ROOT/src/unified/core.hny" "$SANDHI_ENTRY" "$TMPD/sandhi.hny" "$TMPD/sandhi.st" >/dev/null
t0="$(now_ms)"
SA_CMSG="$("$FINAL" "$TMPD/sandhi.hny" "$TMPD/sandhi.elf" 0)"
t1="$(now_ms)"
chmod +x "$TMPD/sandhi.elf"
SANDHI_CMP_MS=$((t1 - t0))
echo "SANDHI_COMPILE: $SA_CMSG stats=($(tr -d '\n' < "$TMPD/sandhi.st")) elapsed_ms=$SANDHI_CMP_MS"

check_sandhi() {
  local d1="$1" d2="$2" i1="$3" i2="$4"
  local od oi
  od="$("$TMPD/sandhi.elf" "$d1" "$d2")"
  oi="$("$TMPD/sandhi.elf" "$i1" "$i2")"
  [[ "$od" == "$oi" ]] || die "Sandhi Deva != IAST for ($d1+$d2): ($od) vs ($oi)"
  cat "$HS_ROOT/src/unified/core.hny" > "$TMPD/hny_s.hny"
  printf '\nhny_s_v = text([todeva(jn(fromany("%s"), fromany("%s"), 1)), text(9), toiast(jn(fromany("%s"), fromany("%s"), 1))])\nask bytes(hny_s_v, length(hny_s_v))\n' "$d1" "$d2" "$d1" "$d2" >> "$TMPD/hny_s.hny"
  local oh
  oh="$("$HNY" run "$TMPD/hny_s.hny" --bytes)"
  [[ "$od" == "$oh" ]] || die "Sandhi native != hny for ($d1+$d2): ($od) vs ($oh)"
  echo "  [sandhi ok] $d1 + $d2 -> $od"
}
check_sandhi "इति" "अपि" "iti" "api"
check_sandhi "महा" "ईशः" "mahā" "īśaḥ"
check_sandhi "रामः" "गच्छति" "rāmaḥ" "gacchati"
check_sandhi "तत्" "च" "tat" "ca"
check_sandhi "सदा" "एव" "sadā" "eva"
W_RC=0; "$TMPD/sandhi.elf" "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" "a" >/dev/null 2>&1 || W_RC=$?
[[ "$W_RC" -eq 3 ]] || die "Sandhi chk64 wall failed (rc=$W_RC)"
echo "[OK] Target 2 core.hny sandhi compiled in ${SANDHI_CMP_MS}ms; 5/5 families Deva==IAST==hny + chk64 wall=3"

echo "=== [5/19] Target 3: Layer 2 Unmodified Anustubh Meter (58 defs, allow_until=1) ==="
cat "$HS_ROOT/src/unified/core.hny" "$HS_ROOT/src/unified/native_sound_agent.hny" "$HS_ROOT/src/unified/snd_pcm_dict.hny" > "$TMPD/meter_b.hny"
METER_ENTRY='[sd_anustubh_count(arg_str(1)), sd_anustubh_ok(arg_str(1)), sd_anustubh_wall(arg_str(1)), nsa_chandas_pattern(arg_str(1))]'
"$TMPD/ts_nat.elf" "$TMPD/meter_b.hny" "$METER_ENTRY" "$TMPD/meter.hny" "$TMPD/meter.st" >/dev/null
t0="$(now_ms)"
MT_CMSG="$("$FINAL" "$TMPD/meter.hny" "$TMPD/meter.elf" 1)"
t1="$(now_ms)"
chmod +x "$TMPD/meter.elf"
METER_CMP_MS=$((t1 - t0))
echo "METER_COMPILE: $MT_CMSG stats=($(tr -d '\n' < "$TMPD/meter.st")) elapsed_ms=$METER_CMP_MS"
MD="$("$TMPD/meter.elf" "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः")"
MI="$("$TMPD/meter.elf" "dharmakṣetre kurukṣetre samavetā yuyutsavaḥ")"
MB="$("$TMPD/meter.elf" "धर्मक्षेत्रे कुरुक्षेत्रे")"
[[ "$MD" == "$MI" && "$MD" == "[16, 1, 0, GGGGLGGGLLGGLGLG]" && "$MB" == "[8, 0, 1, GGGGLGGG]" ]] || die "Meter failed: md=($MD) mi=($MI) mb=($MB)"
echo "[OK] Target 3 Anustubh meter compiled in ${METER_CMP_MS}ms; BG 1.1=$MD (Deva==IAST) + broken=$MB"

echo "=== [6/19] Target 4: Layer 3 Unmodified rupa_engine.hny (lat/noun/form/passive, Deva==IAST) ==="
cat "$HS_ROOT/src/unified/core.hny" "$HS_ROOT/src/unified/rupa_engine.hny" > "$TMPD/rupa_b.hny"
RUPA_ENTRY='[todeva(lat(fromany(arg_str(1)), 0)), toiast(lat(fromany(arg_str(1)), 0)), todeva(noun(fromany(arg_str(2)), 0)), toiast(noun(fromany(arg_str(2)), 0)), todeva(form(fromany(arg_str(3)), 1, 0, 0)), toiast(form(fromany(arg_str(3)), 1, 0, 0)), todeva(passive(fromany(arg_str(1)), 0, 0)), toiast(passive(fromany(arg_str(1)), 0, 0))]'
"$TMPD/ts_nat.elf" "$TMPD/rupa_b.hny" "$RUPA_ENTRY" "$TMPD/rupa.hny" "$TMPD/rupa.st" >/dev/null
t0="$(now_ms)"
RP_CMSG="$("$FINAL" "$TMPD/rupa.hny" "$TMPD/rupa.elf" 1)"
t1="$(now_ms)"
chmod +x "$TMPD/rupa.elf"
RUPA_CMP_MS=$((t1 - t0))
t2="$(now_ms)"
RD="$("$TMPD/rupa.elf" "भू" "देव" "भू")"
RI="$("$TMPD/rupa.elf" "bhū" "deva" "bhū")"
t3="$(now_ms)"
[[ "$RD" == "$RI" && "$RD" == "[भवति, bhavati, देवः, devaḥ, भवति, bhavati, भूयते, bhūyate]" ]] || die "Rupa failed: rd=($RD) ri=($RI)"
echo "[OK] Target 4 Layer 3 rupa_engine compiled in ${RUPA_CMP_MS}ms ($RP_CMSG, stats=$(tr -d '\n' < "$TMPD/rupa.st")), ran in $((t3-t2))ms: $RD"

echo "=== [7/19] Target 5: Layer 4 Unmodified paricaya_any (743 defs, 0-arg memo + growable heap, bit-exact vs honeyspeak.sh word) ==="
L4_ENTRY='bytes(text([paricaya_any(arg_str(1)), text(10)]))'
"$TMPD/ts_nat.elf" "$TMPD/hs46.hny" "$L4_ENTRY" "$TMPD/l4.hny" "$TMPD/l4.st" >/dev/null
t0="$(now_ms)"
L4_CMSG="$("$FINAL" "$TMPD/l4.hny" "$TMPD/l4.elf" 1)"
t1="$(now_ms)"
chmod +x "$TMPD/l4.elf"
L4_CMP_MS=$((t1 - t0))
t2="$(now_ms)"
"$TMPD/l4.elf" "गच्छति" > "$TMPD/l4_deva.out"
t3="$(now_ms)"
"$TMPD/l4.elf" "gacchati" > "$TMPD/l4_iast.out"
t4="$(now_ms)"
L4_RUN_MS=$((t3 - t2))
"$HS_ROOT/honeyspeak.sh" word "गच्छति" > "$TMPD/l4_ref_deva.out"
"$HS_ROOT/honeyspeak.sh" word "gacchati" > "$TMPD/l4_ref_iast.out"
cmp -s "$TMPD/l4_deva.out" "$TMPD/l4_ref_deva.out" || die "Layer 4 paricaya_any Deva != honeyspeak.sh word!"
cmp -s "$TMPD/l4_iast.out" "$TMPD/l4_ref_iast.out" || die "Layer 4 paricaya_any IAST != honeyspeak.sh word!"
echo "[OK] Target 5 Layer 4 paricaya_any compiled in ${L4_CMP_MS}ms ($L4_CMSG, stats=$(tr -d '\n' < "$TMPD/l4.st")), ran in ${L4_RUN_MS}ms / $((t4-t3))ms; Deva==IAST==honeyspeak.sh word SHA-256=$(sha256sum "$TMPD/l4_deva.out" | awk '{print $1}')"

echo "=== [8/19] Target 6: Layer 10 Unmodified nsa_msg_digest_hex/agree AND snd_pcm_dict (sd_dial_c2 + sd_anustubh_weights) ==="
cat "$HS_ROOT/src/unified/core.hny" "$HS_ROOT/src/unified/native_sound_agent.hny" > "$TMPD/l10a_b.hny"
L10A_ENTRY='[nsa_msg_digest_hex(arg_str(1)), nsa_msg_digest_hex(arg_str(2)), nsa_msg_agree(arg_str(1), arg_str(2)), nsa_msg_agree(arg_str(1), "अन्यत्")]'
"$TMPD/ts_nat.elf" "$TMPD/l10a_b.hny" "$L10A_ENTRY" "$TMPD/l10a.hny" "$TMPD/l10a.st" >/dev/null
t0="$(now_ms)"
L10A_CMSG="$("$FINAL" "$TMPD/l10a.hny" "$TMPD/l10a.elf" 1)"
t1="$(now_ms)"
chmod +x "$TMPD/l10a.elf"
L10A_CMP_MS=$((t1 - t0))
L10A_NAT="$("$TMPD/l10a.elf" "धर्मक्षेत्रे कुरुक्षेत्रे" "dharmakṣetre kurukṣetre")"
cat "$TMPD/l10a_b.hny" > "$TMPD/l10a_ref.hny"
printf '\nask bytes(text(["[", nsa_msg_digest_hex("धर्मक्षेत्रे कुरुक्षेत्रे"), ", ", nsa_msg_digest_hex("dharmakṣetre kurukṣetre"), ", ", text(nsa_msg_agree("धर्मक्षेत्रे कुरुक्षेत्रे", "dharmakṣetre kurukṣetre"), 10), ", ", text(nsa_msg_agree("धर्मक्षेत्रे कुरुक्षेत्रे", "अन्यत्"), 10), "]"]))\n' >> "$TMPD/l10a_ref.hny"
L10A_HNY="$("$HNY" run "$TMPD/l10a_ref.hny" --bytes | tr -d '\r\n')"
[[ "$L10A_NAT" == "$L10A_HNY" ]] || die "Layer 10a digest mismatch: nat=($L10A_NAT) vs hny=($L10A_HNY)"

L10B_ENTRY='[sd_dial_c2(6, ratio(1, 2), ratio(1, 3)), sd_dial_c2(4, ratio(3, 4), ratio(2, 5)), sd_anustubh_weights(arg_str(1))]'
"$TMPD/ts_nat.elf" "$TMPD/meter_b.hny" "$L10B_ENTRY" "$TMPD/l10b.hny" "$TMPD/l10b.st" >/dev/null
t0="$(now_ms)"
L10B_CMSG="$("$FINAL" "$TMPD/l10b.hny" "$TMPD/l10b.elf" 1)"
t1="$(now_ms)"
chmod +x "$TMPD/l10b.elf"
L10B_CMP_MS=$((t1 - t0))
L10B_D="$("$TMPD/l10b.elf" "धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः")"
L10B_I="$("$TMPD/l10b.elf" "dharmakṣetre kurukṣetre samavetā yuyutsavaḥ")"
[[ "$L10B_D" == "$L10B_I" && "$L10B_D" == "[3/14, 9/50, [1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 1, 0, 1, 0, 1]]" ]] || die "Layer 10b snd_pcm_dict mismatch: ($L10B_D) vs ($L10B_I)"
cat "$TMPD/meter_b.hny" > "$TMPD/l10b_ref.hny"
printf '\nask [sd_dial_c2(6, ratio(1, 2), ratio(1, 3)), sd_dial_c2(4, ratio(3, 4), ratio(2, 5)), sd_anustubh_weights("धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः")]\n' >> "$TMPD/l10b_ref.hny"
"$HNY" run "$TMPD/l10b_ref.hny" | grep -qF "$L10B_D" || die "Layer 10b snd_pcm_dict != hny!"
echo "[OK] Target 6 Layer 10 digest (${L10A_CMP_MS}ms) & snd_pcm_dict (${L10B_CMP_MS}ms) both bit-exact vs hny!"

echo "=== [9/19] Target 7: Layer 11 world_export.hny (WGSL/GLSL/USDA) & Layer 12 world_esfr.hny (4D-ESFR WGSL) ==="
L11_ENTRY='bytes(we_export_word(arg_str(1), sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_inst_sanskrit(sg_add_prim(sg_empty, sg_prim_sanskrit("गोलः", "सुवर्णेन", 14, 14, 14)), 0, "काचेन", 28, 18, 0), "न्यासः", 0, 0 - 1, 0 - 16, 18, 0), "सन्धिः", 1, 2, 6, 0, 0), 3, cm_lens_preset("चित्रपटः", [0, 38, 0 - 104], [6, 18, 0]), [120, 190, 0 - 110], [255, 244, 224], [1, 36, 40, 0 - 30, 255, 190, 110, 220], 0))'
"$TMPD/ts_nat.elf" "$TMPD/hs46.hny" "$L11_ENTRY" "$TMPD/l11.hny" "$TMPD/l11.st" >/dev/null
t0="$(now_ms)"
L11_CMSG="$("$FINAL" "$TMPD/l11.hny" "$TMPD/l11.elf" 1)"
t1="$(now_ms)"
chmod +x "$TMPD/l11.elf"
L11_CMP_MS=$((t1 - t0))
t2="$(now_ms)"
"$TMPD/l11.elf" "जालचित्रम्" > "$TMPD/nat_exp.wgsl"
"$TMPD/l11.elf" "तेजःसूत्रम्" > "$TMPD/nat_exp.glsl"
"$TMPD/l11.elf" "विश्वलेखः" > "$TMPD/nat_exp.usda"
t3="$(now_ms)"
L11_RUN_MS=$((t3 - t2))
"$HS_ROOT/honeyspeak.sh" export wgsl "$TMPD/ref_exp.wgsl" >/dev/null
"$HS_ROOT/honeyspeak.sh" export glsl "$TMPD/ref_exp.glsl" >/dev/null
"$HS_ROOT/honeyspeak.sh" export usda "$TMPD/ref_exp.usda" >/dev/null
cmp -s "$TMPD/nat_exp.wgsl" "$TMPD/ref_exp.wgsl" || die "Layer 11 WGSL != honeyspeak.sh export!"
cmp -s "$TMPD/nat_exp.glsl" "$TMPD/ref_exp.glsl" || die "Layer 11 GLSL != honeyspeak.sh export!"
cmp -s "$TMPD/nat_exp.usda" "$TMPD/ref_exp.usda" || die "Layer 11 USDA != honeyspeak.sh export!"
echo "[OK] Target 7a Layer 11 world_export compiled in ${L11_CMP_MS}ms ($L11_CMSG, stats=$(tr -d '\n' < "$TMPD/l11.st")), 3 formats in ${L11_RUN_MS}ms: WGSL=$(stat -c '%s' "$TMPD/nat_exp.wgsl")B GLSL=$(stat -c '%s' "$TMPD/nat_exp.glsl")B USDA=$(stat -c '%s' "$TMPD/nat_exp.usda")B SHA-256==honeyspeak.sh"

L12_ENTRY='bytes(ef_emit_esfr_wgsl(sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_inst_sanskrit(sg_add_op_sanskrit(sg_add_op_sanskrit(sg_add_prim(sg_add_op_sanskrit(sg_add_prim(sg_add_prim(sg_empty, sg_prim_sanskrit("तलम्", "शिलया", 0, 0, 0)), sg_prim_sanskrit("कङ्कणम्", "सुवर्णेन", 16, 5, 14)), "न्यासः", 1, 0, 0 - 18, 18, 0), sg_prim_sanskrit("गोलः", "रजतेन", 12, 0, 0)), "न्यासः", 3, 0, 20, 14, 0), "सन्धिः", 2, 4, 8, 0, 0), 3, "काचेन", 0, 26, 70), "योगः", 0, 5, 0, 0, 0), "योगः", 7, 6, 0, 0, 0), 8, cm_lens_preset("मध्यमः", [0, 26, 0 - 108], [0, 26, 0]), [120, 190, 0 - 110], [255, 244, 224], [1, 36, 42, 0 - 30, 255, 190, 110, 220], 0))'
"$TMPD/ts_nat.elf" "$TMPD/hs46.hny" "$L12_ENTRY" "$TMPD/l12.hny" "$TMPD/l12.st" >/dev/null
t0="$(now_ms)"
L12_CMSG="$("$FINAL" "$TMPD/l12.hny" "$TMPD/l12.elf" 1)"
t1="$(now_ms)"
chmod +x "$TMPD/l12.elf"
L12_CMP_MS=$((t1 - t0))
t2="$(now_ms)"
"$TMPD/l12.elf" > "$TMPD/nat_esfr.wgsl"
t3="$(now_ms)"
L12_RUN_MS=$((t3 - t2))
"$HS_ROOT/honeyspeak.sh" esfr "$TMPD/ref_esfr.wgsl" >/dev/null
cmp -s "$TMPD/nat_esfr.wgsl" "$TMPD/ref_esfr.wgsl" || die "Layer 12 4D-ESFR WGSL != honeyspeak.sh esfr!"
echo "[OK] Target 7b Layer 12 world_esfr compiled in ${L12_CMP_MS}ms ($L12_CMSG, stats=$(tr -d '\n' < "$TMPD/l12.st")), ran in ${L12_RUN_MS}ms: 4D-ESFR=$(stat -c '%s' "$TMPD/nat_esfr.wgsl")B SHA-256==honeyspeak.sh"

echo "=== [10/19] Target 8a: Phase 1 + Phase 2 General Programs & Bilingual Deva == IAST ==="
cat > "$TMPD/p1.hny" <<'EOF'
fact(n) = [n * fact(n - 1), 1] at [n <= 1]
fib(n) = [fib(n - 1) + fib(n - 2), n] at [n <= 1]
euclid(a, b) = [euclid(b, a mod b), a] at [b == 0]
is_even(n) = [is_odd(n - 1), 1] at [n == 0]
is_odd(n) = [is_even(n - 1), 0] at [n == 0]
पृच्छ "इत्यपि"
पृच्छ fact(12)
पृच्छ fib(28)
पृच्छ euclid(1071, 462)
पृच्छ is_even(100) * 10 + is_odd(100)
पृच्छ jump_affine(3, 5, 7, 1000000000000, 1000003)
पृच्छ pow_mod(2, 100, 1000000007)
पृच्छ arg(1) + arg(2)
पृच्छ (0 - 7) div 3
पृच्छ (0 - 7) mod 3
पृच्छ 2 ^ 3 ^ 2
पृच्छ abs(-42) + min(9, 4) + max(9, 4) + zero(0) + argc()
EOF
"$FINAL" "$TMPD/p1.hny" "$TMPD/p1.elf" 0 >/dev/null
chmod +x "$TMPD/p1.elf"
P1_OUT="$("$TMPD/p1.elf" 17 -25)"
P1_EXP=$(printf 'इत्यपि\n479001600\n317811\n21\n10\n767\n976371285\n-8\n-3\n2\n512\n58')
[[ "$P1_OUT" == "$P1_EXP" ]] || { echo "P1 GOT:"; printf '%s\n' "$P1_OUT"; echo "P1 EXP:"; printf '%s\n' "$P1_EXP"; die "p1 output mismatch"; }

printf 'कार्यम् f(x, y) = (x विभज्य y) * 100 + (x शेषः y)\nपृच्छ f(47, 5)\n' > "$TMPD/bi_d.hny"
printf 'kāryam f(x, y) = (x vibhajya y) * 100 + (x śeṣaḥ y)\npṛccha f(47, 5)\n' > "$TMPD/bi_i.hny"
"$FINAL" "$TMPD/bi_d.hny" "$TMPD/bi_d.elf" 0 >/dev/null
"$FINAL" "$TMPD/bi_i.hny" "$TMPD/bi_i.elf" 0 >/dev/null
chmod +x "$TMPD/bi_d.elf" "$TMPD/bi_i.elf"
cmp -s "$TMPD/bi_d.elf" "$TMPD/bi_i.elf" || die "Bilingual Deva != IAST ELF!"
[[ "$("$TMPD/bi_d.elf")" == "902" ]] || die "Bilingual ELF output != 902"

cat > "$TMPD/p2.hny" <<'EOF'
supply "HE-JON-01"
TBL = [["अ", 10], ["इति", 42], ["k", 99]]
PA  = [[10, 100], [20, 200]]
sum_s(i, n, acc) = [i + 1, n, acc + i]
sum_d(i, n, acc) = i > n
-- choice sum_to: bounded sum loop
sum_to(n) = until(sum_s(1, n, 0), sum_d) at 2
mk_io(inp, outp) = write_file(outp, bcat_push(bcat_byte(bcat_push(bcat_new(256), inp, 0, 5), 45), inp, 5, length(inp)))
ask [1, 2, [3, 4]]
ask text([72, "ello ", "इत्यपि", 33])
ask text(-12345, 10)
ask text(255, 16)
ask "Hello World" at [6, 11]
ask "इति" at [0, 3]
ask TBL at "इति"
ask PA at 20
ask PA at [0]
ask ("इत्यपि" == "इत्यपि") * 10 + ([1, [2, 3]] == [1, [2, 3]]) + ("a" != "b") * 100
ask sum_to(100)
ask mk_io(read_file(arg_str(1)), arg_str(2))
ask (buf_set(buf_new(4), 2, 777) * 0) + str_find_byte("abc=def", 0, 7, 61)
ask str_hash("hello", 0, 5) == str_hash("xxhelloyy", 2, 7)
ask bytes(text(["RAW:", arg_str(3), text(10)]))
EOF
printf 'HelloWorld!' > "$TMPD/p2_in.txt"
"$FINAL" "$TMPD/p2.hny" "$TMPD/p2.elf" 0 >/dev/null
chmod +x "$TMPD/p2.elf"
P2_OUT="$("$TMPD/p2.elf" "$TMPD/p2_in.txt" "$TMPD/p2_out.txt" "इति")"
P2_EXP=$(printf '[1, 2, [3, 4]]\nHello इत्यपि!\n-12345\nff\nWorld\nइ\n42\n200\n[10, 100]\n111\n5050\n12\n3\n1\nRAW:इति')
[[ "$P2_OUT" == "$P2_EXP" ]] || { echo "P2 GOT:"; printf '%s\n' "$P2_OUT"; echo "P2 EXP:"; printf '%s\n' "$P2_EXP"; die "p2 output mismatch"; }
[[ "$(cat "$TMPD/p2_out.txt")" == "Hello-World!" ]] || die "p2 file I/O mismatch"
echo "[OK] Target 8a Phase 1 & Phase 2 general programs + bilingual ELF verified"

echo "=== [11/19] Target 8b: Tag-3 v0.8.0/v0.9.0 Unit Suite (incl. #48 gcd & #49 lcm + HE-NLM-02), Growable-Heap Stress & Runtime Walls ==="
cat > "$TMPD/p3.hny" <<'EOF'
H1 = holding(4, [1, 2, 3])
H2 = holding_mod(1000003, [7, 11, 13, 17])
hs(i, n, acc) = [i + 1, n, acc + ((buf_set(buf_new(2097152), 1000, i) * 0) + (i mod 7))]
hd(i, n, acc) = i >= n
-- choice stress_heap: allocate 384 MiB across multiple dynamic SYS_mmap slabs
stress_heap(n) = until(hs(0, n, 0), hd) at 2
ask [ratio(6, 9), ratio(-7, 3), ratio(10, -4), ratio_num(ratio(6, 9)), ratio_den(ratio(6, 9)), ratio_num(5), ratio_den(5)]
ask [ratio(1, 2) + ratio(1, 3), 1 - ratio(1, 3), ratio(2, 3) * ratio(9, 4), -ratio(3, 5)]
ask [(ratio(2, 1) == 2), (2 == ratio(2, 1)), (ratio(1, 3) < ratio(1, 2)), (ratio(1, 2) <= ratio(2, 4)), (ratio(-1, 2) > ratio(-2, 3)), (ratio(3, 4) >= ratio(2, 3))]
ask [quotients(5), quotients(0), quotients(-5), quotients(ratio(7, 3)), quotients(ratio(-7, 3)), quotients(ratio(3, 7)), quotients(ratio(-1, 2)), quotients(ratio(355, 113))]
ask [convergents(5), convergents(ratio(7, 3)), convergents(ratio(-7, 3)), convergents(ratio(3, 7)), convergents(ratio(355, 113))]
ask [read("12345", 10), read("-42", 10), read("ff", 16), read("FF", 16), read("0", 10), length(0), length(255), length(256), length(65536)]
ask [gcd(0, 0), gcd(0, 7), gcd(7, 0), gcd(48, 18), gcd(-48, 18), gcd(48, -18), gcd(-48, -18), gcd("a", 2)]
ask [lcm(0, 0), lcm(0, 7), lcm(7, 0), lcm(12, 18), lcm(-12, 18), lcm(12, -18), lcm(-12, -18), lcm(1000000000000, 1000000000000), lcm(100000000000, 150000000000), lcm(2, "b")]
ask digest("")
ask text(digest("abc"), 16)
ask [H1, H1 at "steps", H1 at 0, H1 at [2], H1 at -1, length(H1), total(H1)]
ask [H1 after 1, H1 after -1, H1 + (H1 after 1), (3 * H1) - H1, -H1, read(H1, 2, 3)]
ask holding_jump(H2, 3, 5, 2, 1, 1000000000000)
ask stress_heap(24)
EOF
"$FINAL" "$TMPD/p3.hny" "$TMPD/p3.elf" 0 >/dev/null
chmod +x "$TMPD/p3.elf"
P3_OUT="$("$TMPD/p3.elf")"
SHA_EMP="$(printf '' | sha256sum | awk '{print $1}')"
SHA_ABC="$(printf 'abc' | sha256sum | awk '{print $1}')"
P3_EXP=$(printf '[2/3, -7/3, -5/2, 2, 3, 5, 1]\n[5/6, 2/3, 3/2, -3/5]\n[1, 1, 1, 1, 1, 1]\n[[5], [0], [-5], [2, 3], [-3, 1, 2], [0, 2, 3], [-1, 2], [3, 7, 16]]\n[[5], [2, 7/3], [-3, -2, -7/3], [0, 1/2, 3/7], [3, 22/7, 355/113]]\n[12345, -42, 255, 255, 0, 0, 1, 2, 3]\n[0, 7, 7, 6, 6, 6, 6, 1]\n[0, 0, 0, 36, 36, 36, 36, 1000000000000, 300000000000, 98]\n%s\n%s\n[[1, 2, 3, 0], [1, 2, 3, 0], 1, 3, 0, 4, 6]\n[[0, 1, 2, 3], [2, 3, 0, 1], [1, 3, 5, 3], [2, 4, 6, 0], [-1, -2, -3, 0], [1, 2, 3, 0]]\n[119627, 120651, 121571, 122595]\n66' "$SHA_EMP" "$SHA_ABC")
[[ "$P3_OUT" == "$P3_EXP" ]] || { echo "P3 GOT:"; printf '%s\n' "$P3_OUT"; echo "P3 EXP:"; printf '%s\n' "$P3_EXP"; die "p3 Tag-3/v0.9.0 output mismatch"; }

# Dedicated timing check for holding_jump(..., 10^12)
printf 'H2 = holding_mod(1000003, [7, 11, 13, 17])\nask holding_jump(H2, 3, 5, 2, 1, 1000000000000)\n' > "$TMPD/hj12.hny"
"$FINAL" "$TMPD/hj12.hny" "$TMPD/hj12.elf" 0 >/dev/null
chmod +x "$TMPD/hj12.elf"
t0="$(now_ms)"; HJ_OUT="$("$TMPD/hj12.elf")"; t1="$(now_ms)"; HJ_MS=$((t1 - t0))
[[ "$HJ_OUT" == "[119627, 120651, 121571, 122595]" ]] || die "hj12 output mismatch: $HJ_OUT"

# Bilingual अनन्तरम् == anantaram SHA-256 identical ELFs
printf 'H = holding(4, [10, 20, 30, 40])\nपृच्छ H अनन्तरम् 1\n' > "$TMPD/aft_d.hny"
printf 'H = holding(4, [10, 20, 30, 40])\npṛccha H anantaram 1\n' > "$TMPD/aft_i.hny"
"$FINAL" "$TMPD/aft_d.hny" "$TMPD/aft_d.elf" 0 >/dev/null
"$FINAL" "$TMPD/aft_i.hny" "$TMPD/aft_i.elf" 0 >/dev/null
chmod +x "$TMPD/aft_d.elf" "$TMPD/aft_i.elf"
cmp -s "$TMPD/aft_d.elf" "$TMPD/aft_i.elf" || die "Bilingual अनन्तरम् != anantaram ELF!"
[[ "$("$TMPD/aft_d.elf")" == "[40, 10, 20, 30]" ]] || die "Bilingual after output mismatch"

# Runtime walls (exit code 3)
check_rwall() {
  local name="$1" code="$2"
  printf '%s\n' "$code" > "$TMPD/rw_${name}.hny"
  "$FINAL" "$TMPD/rw_${name}.hny" "$TMPD/rw_${name}.elf" 0 >/dev/null
  chmod +x "$TMPD/rw_${name}.elf"
  local rc=0; "$TMPD/rw_${name}.elf" >/dev/null 2>&1 || rc=$?
  [[ "$rc" -eq 3 ]] || die "runtime wall $name expected exit 3, got $rc"
}
check_rwall "list_oob"      "ask [0] at 1"
check_rwall "ratio_div0"    "ask ratio(1, 0)"
check_rwall "hold_oversize" "ask holding(2, [1, 2, 3])"
check_rwall "read2_bad"     'ask read("bad", 10)'
check_rwall "len_neg"       "ask length(-1)"
check_rwall "gcd_hold"      "ask gcd(holding(2, [1, 2]), 2)"
check_rwall "gcd_list"      "ask gcd([1], 2)"
check_rwall "gcd_rat"       "ask gcd(ratio(1, 2), 2)"
check_rwall "lcm_hold"      "ask lcm(2, holding(2, [1, 2]))"
check_rwall "lcm_list"      "ask lcm(2, [1])"
check_rwall "lcm_rat"       "ask lcm(2, ratio(1, 2))"
echo "[OK] Target 8b v0.9.0 runtime (ratio/quotients/convergents/read2/gcd/lcm/digest/holding/after/holding_jump 10^12 in ${HJ_MS}ms, 384 MiB growable heap, bilingual अनन्तरम्==anantaram, 11/11 runtime walls=3)"

echo "=== [12/19] Target 8c: v1.0.0 65-Routine Arbitrary-Precision BigInt (Tag-3 kind=4), 2-Arg bytes(val,n) & 10 BigInt/Bytes2 Walls ==="
cat > "$TMPD/p4_big.hny" <<'EOF'
P61M = 2305843009213693951
P61  = 2305843009213693952
M61  = 0 - 2305843009213693952
B30  = 10 ^ 30
B1608 = 256 ^ 1608
ask [P61M + 1 == P61, (P61M + 1) - 1 == P61M, -M61 == P61, -(P61M + 1) == M61, B30 - B30 == 0, zero(B30), zero(B30 - B30)]
ask [B30 == 1000000000000000000000000000000, text(B30, 10) == "1000000000000000000000000000000", text(0 - B30, 10) == "-1000000000000000000000000000000"]
ask [length(B1608), length(B1608 - 1), (B1608 div (256 ^ 1600)) == (256 ^ 8), (256 ^ 8) == 18446744073709551616]
ask [65537 * 786433 * 998244353 == 51449972667863334913, 65537 * 786433 * 998244353]
ask [((0 - 100000000000000000000) div 3) == (0 - 33333333333333333334), (0 - 100000000000000000000) mod 3]
ask [((0 - 100000000000000000000) div 10000000000000000000) == (0 - 10), (0 - 100000000000000000000) mod 10000000000000000000]
ask [((0 - 100000000000000000001) div 10000000000000000000) == (0 - 11), ((0 - 100000000000000000001) mod 10000000000000000000) == 9999999999999999999]
ask [gcd(B30, 10 ^ 25) == (10 ^ 25), lcm(10 ^ 15, (10 ^ 15) + 1) == 1000000000000001000000000000000]
ask [text((256 ^ 10) + 17, 16) == "100000000000000000011", text(0 - ((256 ^ 10) + 17), 16) == "-100000000000000000011"]
ask [read("1000000000000000000000000000000", 10) == B30, read("-1000000000000000000000000000000", 10) == (0 - B30), read("100000000000000000011", 16) == ((256 ^ 10) + 17)]
ask [(0 - B30) < 0, 0 < B30, B30 > (10 ^ 29), (0 - B30) < (0 - (10 ^ 29)), (10 ^ 20) * (10 ^ 20) == (10 ^ 40)]
ask ((256 ^ 16) + 12345) div ((256 ^ 8) + 7)
ask ((256 ^ 16) + 12345) mod ((256 ^ 8) + 7)
EOF
"$FINAL" "$TMPD/p4_big.hny" "$TMPD/p4_big.elf" 0 >/dev/null
chmod +x "$TMPD/p4_big.elf"
"$TMPD/p4_big.elf" > "$TMPD/p4_nat.out"
"$HNY" run "$TMPD/p4_big.hny" --values > "$TMPD/p4_hny.out"
cmp -s "$TMPD/p4_nat.out" "$TMPD/p4_hny.out" || { diff -u "$TMPD/p4_hny.out" "$TMPD/p4_nat.out"; die "v1.0.0 BigInt native != ~/bin/hny!"; }

cat > "$TMPD/p4_amm.hny" <<'EOF'
B30 = 10 ^ 30
ask [abs(0 - B30) == B30, min(B30, 0 - B30) == (0 - B30), max(B30, 5) == B30, min(5, B30) == 5, max(0 - B30, 0 - 5) == (0 - 5)]
EOF
"$FINAL" "$TMPD/p4_amm.hny" "$TMPD/p4_amm.elf" 0 >/dev/null
chmod +x "$TMPD/p4_amm.elf"
[[ "$("$TMPD/p4_amm.elf")" == "[1, 1, 1, 1, 1]" ]] || die "v1.0.0 BigInt abs/min/max failed"

cat > "$TMPD/p4_b2.hny" <<'EOF'
ask bytes(65 * 65536 + 0 * 256 + 66, 3)
ask bytes(0, 4)
ask bytes(256 + 65, 1)
ask bytes(1, 0)
ask bytes((256 ^ 10) + 65, 11)
EOF
"$FINAL" "$TMPD/p4_b2.hny" "$TMPD/p4_b2.elf" 0 >/dev/null
chmod +x "$TMPD/p4_b2.elf"
"$TMPD/p4_b2.elf" > "$TMPD/p4_b2_nat.bin"
"$HNY" run "$TMPD/p4_b2.hny" --bytes > "$TMPD/p4_b2_hny.bin"
cmp -s "$TMPD/p4_b2_nat.bin" "$TMPD/p4_b2_hny.bin" || die "v1.0.0 bytes(val, n) != ~/bin/hny --bytes!"
B2_HEX="$(od -An -tx1 -v "$TMPD/p4_b2_nat.bin" | tr -d ' \n')"
[[ "$B2_HEX" == "41004200000000410100000000000000000041" ]] || die "v1.0.0 bytes(val, n) bad hex: $B2_HEX"

check_rwall "len_neg_big"   "ask length(0 - (10 ^ 30))"
check_rwall "bytes2_neg"    "ask bytes(0 - 1, 4)"
check_rwall "bytes2_negbig" "ask bytes(0 - (10 ^ 30), 4)"
check_rwall "bytes2_neglen" "ask bytes(1, 0 - 1)"
check_rwall "bytes2_str"    'ask bytes("abc", 3)'
check_rwall "big_div0"      "ask (10 ^ 30) div 0"
check_rwall "big_div_neg"   "ask (10 ^ 30) div (0 - 3)"
check_rwall "big_mod0"      "ask (10 ^ 30) mod 0"
check_rwall "big_mod_neg"   "ask (10 ^ 30) mod (0 - 3)"
check_rwall "pow_neg"       "ask 2 ^ (0 - 1)"
echo "[OK] Target 8c v1.0.0 BigInt (10^30, 256^1608, Garner CRT, neg div/mod, gcd/lcm, text/read, abs/min/max) == ~/bin/hny; bytes(val,n) 19B exact ($B2_HEX); 10/10 BigInt/bytes2 walls=3"

echo "=== [13/19] Target 9: Unified Native Bare-Metal Silicon Compiler (progs/hsc_silicon_cli.hny -> hsc_silicon.elf) & 100% SHA-256 Parity ==="
SIL_ELF="$OUT_DIR/hsc_silicon.elf"
cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_treeshake.hny" "$ROOT/src/hsc_jump_lower.hny" "$ROOT/src/hsc_spirv.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_netlist.hny" "$ROOT/src/hsc_parser.hny" "$ROOT/src/hsc_crt_clocks.hny" "$ROOT/src/hsc_geometry.hny" "$ROOT/src/hsc_epistemic_abi.hny" "$ROOT/src/hsc_model_physics.hny" "$ROOT/src/hsc_scout_silicon.hny" "$ROOT/src/hsc_witness_compiler.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_epistemic_native.hny" "$ROOT/src/hsc_native_x86.hny" "$ROOT/progs/hsc_silicon_cli.hny" > "$TMPD/sil_bundle.hny"
"$TMPD/ts_nat.elf" "$TMPD/sil_bundle.hny" 'bytes(hscli_main())' "$TMPD/sil_shaken.hny" "$TMPD/sil_shaken.st" >/dev/null
t0="$(now_ms)"
SIL_CMSG="$("$FINAL" "$TMPD/sil_shaken.hny" "$SIL_ELF" 1)"
t1="$(now_ms)"
chmod +x "$SIL_ELF"
SIL_CMP_MS=$((t1 - t0))
readelf -h "$SIL_ELF" | grep -q 'X86-64' || die "hsc_silicon.elf readelf X86-64 failed"
readelf -h "$SIL_ELF" | grep -q '0x400078' || die "hsc_silicon.elf entry 0x400078 failed"

SIL_CHECKS=0
sil_cmp_file() {
  local lbl="$1"; shift
  local -a sa=() ca=()
  local m=0
  while [[ $# -gt 0 ]]; do
    if [[ "$1" == "--" ]]; then m=1; shift; continue; fi
    if (( m == 0 )); then sa+=("$1"); else ca+=("$1"); fi
    shift
  done
  "$SIL_ELF" "${sa[@]}" > "$TMPD/s_${lbl}.sil"
  "${ca[@]}" -o "$TMPD/s_${lbl}.cli"
  cmp -s "$TMPD/s_${lbl}.sil" "$TMPD/s_${lbl}.cli" || die "hsc_silicon.elf SHA-256 mismatch on $lbl"
  [[ -s "$TMPD/s_${lbl}.sil" ]] || die "hsc_silicon.elf empty output on $lbl"
  SIL_CHECKS=$((SIL_CHECKS + 1))
}
sil_cmp_out() {
  local lbl="$1"; shift
  local -a sa=() ca=()
  local m=0
  while [[ $# -gt 0 ]]; do
    if [[ "$1" == "--" ]]; then m=1; shift; continue; fi
    if (( m == 0 )); then sa+=("$1"); else ca+=("$1"); fi
    shift
  done
  "$SIL_ELF" "${sa[@]}" > "$TMPD/s_${lbl}.sil"
  "${ca[@]}" > "$TMPD/s_${lbl}.cli"
  cmp -s "$TMPD/s_${lbl}.sil" "$TMPD/s_${lbl}.cli" || die "hsc_silicon.elf SHA-256 mismatch on $lbl"
  [[ -s "$TMPD/s_${lbl}.sil" ]] || die "hsc_silicon.elf empty output on $lbl"
  SIL_CHECKS=$((SIL_CHECKS + 1))
}

# 6 SPIR-V 1.3 shaders (+ kind=3 choice-gate)
sil_cmp_file "spv1d"   spirv 1 64 1 997 1 3 5 0 7 11 -- "$ROOT/honeyspeakc.sh" spirv --kind 1 --w 64 --h 1 --m 997 --ticks 1 --c0 3 --cr 5 --cl 0 --bias 7 --seed 11
sil_cmp_file "spvgate" spirv 3 64 1 997 1 3 5 0 7 11 -- "$ROOT/honeyspeakc.sh" spirv --kind 3 --w 64 --h 1 --m 997 --ticks 1 --c0 3 --cr 5 --cl 0 --bias 7 --seed 11
sil_cmp_file "crtspv"  crt-spv 65537 786433 64 3 5 7 -- "$ROOT/honeyspeakc.sh" crt --target spv --p1 65537 --p2 786433 --w 64 --c0 3 --cr 5 --bias 7
sil_cmp_file "hexspv"  hex-spv 8 8 997 3 2           -- "$ROOT/honeyspeakc.sh" hex --target spv --w 8 --h 8 --m 997 --c0 3 --cn 2
sil_cmp_file "cpespv"  model-cpe-spv 64 17           -- "$ROOT/honeyspeakc.sh" model-physics --target cpe-spv --w 64 --delta 17
sil_cmp_file "scspv"   scout-spv 64 101              -- "$ROOT/honeyspeakc.sh" scout-silicon --target scout-spv --w 64 --base 101
sil_cmp_file "icospv"  scout-ico-spv 4               -- "$ROOT/honeyspeakc.sh" scout-silicon --target ico-spv --r-sq 4

# 14 Bare-Metal Silicon ELFs (+ wheel M5/M6/M7)
sil_cmp_file "x86"     elf-x86 1000003 1000000000000 3 5 7 -- "$ROOT/honeyspeakc.sh" elf-x86 --m 1000003 --ticks 1000000000000 --c0 3 --bias 5 --seed 7
sil_cmp_file "avx2"    elf-avx2 3 5 1 2 3 4 5 6 7 8        -- "$ROOT/honeyspeakc.sh" elf-avx2 --c0 3 --bias 5 --lanes 1,2,3,4,5,6,7,8
sil_cmp_file "riscv"   elf-riscv 8 997 3 5 1               -- "$ROOT/honeyspeakc.sh" elf-riscv --w 8 --m 997 --c0 3 --bias 5 --seed 1
sil_cmp_file "crtx86"  crt-x86 65537 786433 998244353 3 7 1000000000000 -- "$ROOT/honeyspeakc.sh" crt --target x86 --p1 65537 --p2 786433 --p3 998244353 --a 3 --seed 7 --ticks 1000000000000
sil_cmp_file "pca31"   pca31 4 6 10                        -- "$ROOT/honeyspeakc.sh" pca31 --sq 4 --hex 6 --ten 10
sil_cmp_file "wh5"     wheel 5                             -- "$ROOT/honeyspeakc.sh" wheel --k 5
sil_cmp_file "wh6"     wheel 6                             -- "$ROOT/honeyspeakc.sh" wheel --k 6
sil_cmp_file "wh7"     wheel 7                             -- "$ROOT/honeyspeakc.sh" wheel --k 7
sil_cmp_file "judge"   judge-elf 4 1 6 3 12                -- "$ROOT/honeyspeakc.sh" judge-elf --m1 4 --r1 1 --m2 6 --r2 3 --q 12
sil_cmp_file "cpeavx"  model-cpe-avx2 17 5                 -- "$ROOT/honeyspeakc.sh" model-physics --target cpe-avx2 --p1 17 --p2 5
sil_cmp_file "ewx86"   model-ew-x86 3                      -- "$ROOT/honeyspeakc.sh" model-physics --target ew-x86 --n 3
sil_cmp_file "fermat"  scout-fermat 998244347 8            -- "$ROOT/honeyspeakc.sh" scout-silicon --target fermat-x86 --base 998244347 --count 8
sil_cmp_file "swheel"  scout-wheel 101                     -- "$ROOT/honeyspeakc.sh" scout-silicon --target wheel-avx2 --base 101
sil_cmp_file "holo"    scout-holo 1 16                     -- "$ROOT/honeyspeakc.sh" scout-silicon --target holo-x86 --base 1 --count 16
sil_cmp_file "snf"     scout-snf 1 12                      -- "$ROOT/honeyspeakc.sh" scout-silicon --target snf-x86 --base 1 --count 12
sil_cmp_file "icox86"  scout-ico-x86 1 10 4                -- "$ROOT/honeyspeakc.sh" scout-silicon --target ico-x86 --base 1 --count 10 --r-sq 4

# Execute bare-metal emitted Linux x86-64/AVX2 ELFs directly
chmod +x "$TMPD"/s_*.sil
sil_exec_rc() {
  local lbl="$1" exp_rc="$2" exp_out="${3:-}"
  local rc=0 out=""
  out="$("$TMPD/s_${lbl}.sil")" || rc=$?
  [[ "$rc" -eq "$exp_rc" ]] || die "emitted ELF $lbl expected rc=$exp_rc, got $rc"
  if [[ -n "$exp_out" ]]; then
    [[ "$out" == "$exp_out" ]] || die "emitted ELF $lbl expected out='$exp_out', got '$out'"
  fi
}
sil_exec_rc "x86"    14
sil_exec_rc "avx2"   148
sil_exec_rc "crtx86" 29
sil_exec_rc "pca31"  180
sil_exec_rc "wh7"    43
sil_exec_rc "judge"  1
sil_exec_rc "cpeavx" 175
sil_exec_rc "ewx86"  5
sil_exec_rc "fermat" 1  "CCCPCCCC"
sil_exec_rc "swheel" 91
sil_exec_rc "holo"   15 "GRGGGGGGGGGGGGGG"
sil_exec_rc "snf"    4  "EEOEEOEEOEEO"
sil_exec_rc "icox86" 2  "IIOOOOOOOO"

# Verilog RTL & Gate Summary
sil_cmp_out "netv"     netlist 0 1 16 1 997 1000 3 5 7 11 13 -- "$ROOT/honeyspeakc.sh" netlist --kind 1 --w 16 --h 1 --m 997 --ticks 1000 --c0 3 --cr 5 --cl 7 --bias 11 --seed 13
sil_cmp_out "netsum"   netlist 1 1 16 1 997 1000 3 5 7 11 13 -- "$ROOT/honeyspeakc.sh" netlist --summary --kind 1 --w 16 --h 1 --m 997 --ticks 1000 --c0 3 --cr 5 --cl 7 --bias 11 --seed 13
sil_cmp_out "hexv"     hex-verilog 8 8 997 3 2               -- "$ROOT/honeyspeakc.sh" hex --target verilog --w 8 --h 8 --m 997 --c0 3 --cn 2

# Jump .hny Emitters
sil_cmp_out "jk1"      jump 1 16 1 997 1000 3 5 0 7 11     -- "$ROOT/honeyspeakc.sh" jump --kind 1 --w 16 --h 1 --m 997 --ticks 1000 --c0 3 --cr 5 --cl 0 --bias 7 --seed 11
sil_cmp_out "jk2"      jump 2 16 1 997 1000 3 5 0 7 11     -- "$ROOT/honeyspeakc.sh" jump --kind 2 --w 16 --h 1 --m 997 --ticks 1000 --c0 3 --cr 5 --cl 0 --bias 7 --seed 11
sil_cmp_out "jk3"      jump 3 16 1 997 1000 3 5 0 7 11     -- "$ROOT/honeyspeakc.sh" jump --kind 3 --w 16 --h 1 --m 997 --ticks 1000 --c0 3 --cr 5 --cl 0 --bias 7 --seed 11
sil_cmp_out "jk4"      jump 4 16 1 997 1000 3 5 0 7 11     -- "$ROOT/honeyspeakc.sh" jump --kind 4 --w 16 --h 1 --m 997 --ticks 1000 --c0 3 --cr 5 --cl 0 --bias 7 --seed 11
sil_cmp_out "crthny"   crt-hny 65537 786433 998244353 3 5 7 1000000000000 -- "$ROOT/honeyspeakc.sh" crt --target hny --a 3 --b 5 --seed 7 --ticks 1000000000000
sil_cmp_out "hexhny"   hex-hny 8 8 997 1000000 3 2 7       -- "$ROOT/honeyspeakc.sh" hex --target hny --w 8 --h 8 --m 997 --ticks 1000000 --c0 3 --cn 2 --seed 7
sil_cmp_out "gsb"      steel-bar 100                       -- "$ROOT/honeyspeakc.sh" steel-bar --n 100
sil_cmp_out "mod1"     model-hny 1 3 8                     -- "$ROOT/honeyspeakc.sh" model-physics --target hny --mode 1 --a1 3 --a2 8
sil_cmp_out "mod2"     model-hny 2 17 5                    -- "$ROOT/honeyspeakc.sh" model-physics --target hny --mode 2 --a1 17 --a2 5
sil_cmp_out "mod3"     model-hny 3 10 12                   -- "$ROOT/honeyspeakc.sh" model-physics --target hny --mode 3 --a1 10 --a2 12

# RTL Equivalence Prover (valid=1 + planted fault=0)
RTL_V="$("$SIL_ELF" rtl-equiv 997 3 5 2 11 | tr -d '[:space:]')"
RTL_F="$("$SIL_ELF" rtl-equiv 997 3 5 2 3 6 2 11 | tr -d '[:space:]')"
[[ "$RTL_V" == "1" && "$RTL_F" == "0" ]] || die "hsc_silicon.elf rtl-equiv failed: valid=$RTL_V fault=$RTL_F"

# 17/17 Bilingual Sanskrit Dispatch (Deva == IAST == honeyspeakc.sh)
SIL_DEVA=( "मधुवाक्संकलकः" "संकलकः" "वृक्षशोधनम्" "लङ्घनम्" "कणकूटः" "शिलायन्त्रम्" "परिपथजालम्" "पदविभागः" "घटिकाचक्रम्" "षट्कोणम्" "प्रमाणपत्रम्" "एकीकरणम्" "क्षेत्रगणितम्" "शिलावेगः" "साक्ष्यसंकलकः" "वाक्यविन्यासः" "यन्त्रसंकलकः" )
SIL_IAST=( "madhuvāksaṃkalakaḥ" "saṃkalakaḥ" "vṛkṣaśodhanam" "laṅghanam" "kaṇakūṭaḥ" "śilāyantram" "paripathajālam" "padavibhāgaḥ" "ghaṭikācakram" "ṣaṭkoṇam" "pramāṇapatram" "ekīkaraṇam" "kṣetragaṇitam" "śilāvegaḥ" "sākṣyasaṃkalakaḥ" "vākyavinyāsaḥ" "yantrasaṃkalakaḥ" )
for idx in "${!SIL_DEVA[@]}"; do
  _sd="$("$SIL_ELF" dispatch "${SIL_DEVA[$idx]}")"
  _si="$("$SIL_ELF" dispatch "${SIL_IAST[$idx]}")"
  _sc="$("$ROOT/honeyspeakc.sh" dispatch "${SIL_DEVA[$idx]}")"
  [[ "$_sd" == "$_si" && "$_sd" == "$_sc" && "$_sd" == HONEYSPEAKC_V6\ id=${idx}\ * ]] || die "dispatch mismatch at id=$idx"
done
[[ -z "$("$SIL_ELF" dispatch "unknown_term")" ]] || die "dispatch unknown_term not empty"
echo "[OK] Target 9 out/hsc_silicon.elf compiled in ${SIL_CMP_MS}ms ($SIL_CMSG, stats=$(tr -d '\n' < "$TMPD/sil_shaken.st")); ${SIL_CHECKS}/${SIL_CHECKS} SHA-256==hny + 13 live ELF execs + rtl-equiv(1/0) + 17/17 Deva==IAST dispatch"

echo "=== [14/19] Target 10: Unmodified C13 32-Family Witness Compiler (hsc_witness.elf) ==="
cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_parser.hny" "$ROOT/src/hsc_witness_compiler.hny" > "$TMPD/wit_base.hny"
cat >> "$TMPD/wit_base.hny" <<'EOF'
hsx_w_sp(b) = ((b == 32) + (b == 9) + (b == 13)) > 0
hsx_w_sk_s(t, i, e) = [t, i + 1, e]
hsx_w_sk_d(t, i, e) = ((i >= e) + (1 - hsx_w_sp(t at i))) > 0
-- choice hsx_w_sk: skip leading whitespace in .hsk line
hsx_w_sk(t, i, e) = until(hsx_w_sk_s(t, i, e), hsx_w_sk_d) at 1
hsx_w_tr_s(t, s, e) = [t, s, e - 1]
hsx_w_tr_d(t, s, e) = ((e <= s) + (1 - hsx_w_sp(t at (e - 1)))) > 0
-- choice hsx_w_tr: trim trailing whitespace in .hsk line
hsx_w_tr(t, s, e) = until(hsx_w_tr_s(t, s, e), hsx_w_tr_d) at 2
hsx_w_is_cmt(t, p, e) = [0, (((t at p) == 35) + (((p + 1) < e) * ((t at p) == 45) * ((t at (p + 1)) == 45))) > 0] at [p < e]
hsx_w_ln_chk(t, n, p, j, e) = [[t, n, j + 1, "", 0], [t, n, n, t at [p, e], 1]] at [(p < e) * (1 - hsx_w_is_cmt(t, p, e))]
hsx_w_ln_j(t, n, i, j) = hsx_w_ln_chk(t, n, hsx_w_sk(t, i, j), j, hsx_w_tr(t, i, j))
hsx_w_ln_s(t, n, i, res, ok) = hsx_w_ln_j(t, n, i, str_find_byte(t, i, n, 10))
hsx_w_ln_d(t, n, i, res, ok) = (ok + (i >= n)) > 0
-- choice hsx_w_first: extract first witness statement line from .hsk file
hsx_w_first(t) = until(hsx_w_ln_s(t, length(t), 0, "", 0), hsx_w_ln_d) at 3
hsx_w_src() = [arg_str(1), hsx_w_first(read_file(arg_str(2)))] at [(argc() == 2) * (arg_str(1) == "--file")]
EOF
WIT_ELF="$OUT_DIR/hsc_witness.elf"
"$TMPD/ts_nat.elf" "$TMPD/wit_base.hny" 'bytes(hsx_compile_bundle(hsx_w_src()))' "$TMPD/wit_shaken.hny" "$TMPD/wit_shaken.st" >/dev/null
t0="$(now_ms)"
WIT_CMSG="$("$FINAL" "$TMPD/wit_shaken.hny" "$WIT_ELF" 1)"
t1="$(now_ms)"
chmod +x "$WIT_ELF"
WIT_CMP_MS=$((t1 - t0))

WIT_D1="प्रमेयम् द्विमूलयोगः 100000 11 99989 सिद्धम् ।"
WIT_I1="prameyam dvimūlayogaḥ 100000 11 99989 siddham |"
WIT_D2="प्रमेयम् चक्रन्यूनम् 97 2 सिद्धम् ।"
WIT_I2="prameyam cakranyūnam 97 2 siddham |"
"$WIT_ELF" "$WIT_D1" > "$TMPD/w_d1.out"
"$WIT_ELF" "$WIT_I1" > "$TMPD/w_i1.out"
"$WIT_ELF" "$WIT_D2" > "$TMPD/w_d2.out"
"$WIT_ELF" "$WIT_I2" > "$TMPD/w_i2.out"
cmp -s "$TMPD/w_d1.out" "$TMPD/w_i1.out" || die "hsc_witness.elf Deva != IAST (Goldbach)"
cmp -s "$TMPD/w_d2.out" "$TMPD/w_i2.out" || die "hsc_witness.elf Deva != IAST (Carmichael/DWH)"
printf '%s\n-- IAST: %s\n' "$WIT_D1" "$WIT_I1" > "$TMPD/w_d1.hsk"
"$WIT_ELF" --file "$TMPD/w_d1.hsk" > "$TMPD/w_f1.out"
cmp -s "$TMPD/w_d1.out" "$TMPD/w_f1.out" || die "hsc_witness.elf --file mismatch"
cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_parser.hny" "$ROOT/src/hsc_witness_compiler.hny" > "$TMPD/w_hny.hny"
printf '\nw_b = hsx_compile_bundle("%s")\nask bytes(w_b, length(w_b))\n' "$WIT_D1" >> "$TMPD/w_hny.hny"
"$HNY" run "$TMPD/w_hny.hny" --bytes > "$TMPD/w_hny.out"
cmp -s "$TMPD/w_d1.out" "$TMPD/w_hny.out" || die "hsc_witness.elf != ~/bin/hny!"
WIT_BAD="$("$WIT_ELF" "अमान्यम् 123 ।")"
grep -q $'^0\t0\t0\t0$' <<< "$WIT_BAD" || die "hsc_witness.elf did not refuse malformed witness"
echo "[OK] Target 10 out/hsc_witness.elf compiled in ${WIT_CMP_MS}ms ($WIT_CMSG, stats=$(tr -d '\n' < "$TMPD/wit_shaken.st")); Deva==IAST==--file==hny + fault refused"

echo "=== [15/19] Target 11: Self-Hosted Native Unified Graphify Builder (progs/graphify.hny -> hsc_graphify.elf) ==="
GR_ELF="$OUT_DIR/hsc_graphify.elf"
t0="$(now_ms)"
GR_CMSG="$("$FINAL" "$ROOT/progs/graphify.hny" "$GR_ELF" 0)"
t1="$(now_ms)"
chmod +x "$GR_ELF"
GR_CMP_MS=$((t1 - t0))
cat > "$TMPD/gr_mini.tsv" <<EOF
$ROOT/src/hsc_ir.hny	honeyspeakc	honeyspeakc/src/hsc_ir.hny	library	HSC C1	30	honey
$ROOT/src/hsc_parser.hny	honeyspeakc	honeyspeakc/src/hsc_parser.hny	library	HSC C7	36	honey
$ROOT/src/hsc_witness_compiler.hny	honeyspeakc	honeyspeakc/src/hsc_witness_compiler.hny	library	HSC C13	42	honey
$ROOT/honeyspeakc.sh	honeyspeakc	honeyspeakc/honeyspeakc.sh	cli	HSC CLI	44	bash
EOF
COMMIT_SHA="$(git -C "$ROOT" rev-parse HEAD 2>/dev/null || echo 'unknown')"
t2="$(now_ms)"
GR_OUT="$("$GR_ELF" "$TMPD/gr_mini.tsv" "$COMMIT_SHA" "$TMPD/gr_mini.json")"
t3="$(now_ms)"
GR_RUN_MS=$((t3 - t2))
grep -q '^GRAPHIFY_NATIVE_OK: files=4 ' <<< "$GR_OUT" || die "hsc_graphify.elf bad output: $GR_OUT"
jq -e '.directed == false and .multigraph == false and .graph.schema_version == 1 and (.nodes|length) > 500 and (.links|length) > 1000 and ([.links[] | select(.source == .target)] | length) == 0' "$TMPD/gr_mini.json" >/dev/null || die "hsc_graphify.elf JSON schema check failed"
echo "[OK] Target 11 out/hsc_graphify.elf compiled in ${GR_CMP_MS}ms ($GR_CMSG), mini-graph in ${GR_RUN_MS}ms: $GR_OUT (jq valid, 0 self-loops)"

echo "=== [16/19] Target 12: v1.1.0 2D Placed Holdings (square/hexagonal, along/here/zero/lift/file/[a..b], 2D 10^12 Matrix Jumps, api_ganita_proofs, HE-NLM-02, Tuples & 8 Walls) ==="
printf 'ABCDEFGH' > "$TMPD/f8.bin"
cat > "$TMPD/p5_2d.hny" <<EOF
sq = square(2)
hx = hexagonal(2)
h1 = holding(sq, [4, 3], [0..11])
sh0(u) = along(u, 0)
sh1(u) = along(u, 1)
sh2(u) = along(u, 2)
sh3(u) = along(u, 3)
sh01(u) = along(along(u, 0), 1)
ask [[0..0], [0..5], length([0..342])]
ask [h1 at [0, 0], h1 at [1, 0], h1 at [0, 1], h1 at [3, 2]]
ask [(sh0(h1) after 1) at [0, 0], (sh1(h1) after 1) at [0, 0], (sh2(h1) after 1) at [0, 0], (sh3(h1) after 1) at [0, 0]]
ask [(sh0(h1) after 1) at [1, 1], (sh1(h1) after 1) at [1, 1], (sh2(h1) after 1) at [1, 1], (sh3(h1) after 1) at [1, 1], (sh01(h1) after 1) at [1, 1]]
h32 = holding(sq, [3, 2], [0..5])
hs = holding(sq, [3, 2], 7)
ask [h32 at [4, 0], h32 at [0 - 1, 0], hs at [0, 0], hs at [2, 1], total(hs)]
hh = holding(hx, [4, 4], [0..15])
hx0(u) = along(u, 0)
hx1(u) = along(u, 1)
hx2(u) = along(u, 2)
hx3(u) = along(u, 3)
hx4(u) = along(u, 4)
hx5(u) = along(u, 5)
ask [(hx0(hh) after 1) at [1, 1], (hx1(hh) after 1) at [1, 1], (hx2(hh) after 1) at [1, 1], (hx3(hh) after 1) at [1, 1], (hx4(hh) after 1) at [1, 1], (hx5(hh) after 1) at [1, 1]]
ask [(hx0(hh) after 1) at [1, 2], (hx1(hh) after 1) at [1, 2], (hx2(hh) after 1) at [1, 2], (hx3(hh) after 1) at [1, 2], (hx4(hh) after 1) at [1, 2], (hx5(hh) after 1) at [1, 2]]
ask [(hx0(hh) after 1) at [0, 0], (hx1(hh) after 1) at [0, 0], (hx2(hh) after 1) at [0, 0], (hx3(hh) after 1) at [0, 0], (hx4(hh) after 1) at [0, 0], (hx5(hh) after 1) at [0, 0]]
ask [(hx0(hh) after 1) at [3, 3], (hx1(hh) after 1) at [3, 3], (hx2(hh) after 1) at [3, 3], (hx3(hh) after 1) at [3, 3], (hx4(hh) after 1) at [3, 3], (hx5(hh) after 1) at [3, 3]]
hr0(u) = here at [0]
hr1(u) = here at [1]
ask [(hr0(h1) after 1) at [2, 1], (hr1(h1) after 1) at [2, 1]]
r = read(2, 7, 1)
ask [r == 2, r == 9, r + 6, r * 4, r - 5, r ^ 3, 0 - r, zero(r), zero(read(0, 7, 1))]
ask [[10, 20] at [r == 2], [10, 20] at [r == 3], lift(r), lift(r, 2), lift(read(6, 7, 1), 2)]
r7 = read(holding(sq, [4, 1], [0, 1, 2, 6]), 7, 1)
ask [total(r7), total(lift(r7)), total(lift(r7, 2))]
fh = file("$TMPD/f8.bin", [4, 2], 0)
fh2 = read(file("$TMPD/f8.bin", [4, 1], 2), 2, 8)
bis(u, c) = [zero(u - c), c]
ask [fh at [0, 0], fh at [3, 0], fh at [0, 1], fh at [3, 1], total(lift(fh2, 8)), total(lift((bis(fh2, 67) after 1) at 0, 8))]
eq2(x, y) = [zero(x * x + y * y - 1), y]
xs = read(holding(sq, [7, 7], [0..48]), 7, 1)
ys = read(holding(sq, [7, 7], [0,0,0,0,0,0,0, 1,1,1,1,1,1,1, 2,2,2,2,2,2,2, 3,3,3,3,3,3,3, 4,4,4,4,4,4,4, 5,5,5,5,5,5,5, 6,6,6,6,6,6,6]), 7, 1)
ask total(lift((eq2(xs, ys) after 1) at 0, 3))
lin2(u) = 3 * u + 2 * along(u, 0) + 5 * along(u, 2)
h2m = read(holding(sq, [4, 3], [0..11]), 997, 1)
hlin(u) = 3 * u + 2 * along(u, 0) + 2 * along(u, 1) + 2 * along(u, 2) + 2 * along(u, 3) + 2 * along(u, 4) + 2 * along(u, 5)
hm = read(holding(hx, [4, 4], [0..15]), 997, 1)
ask [(lin2(h2m) after 1) at [1, 1], (lin2(h2m) after 5) at [1, 1], (lin2(h2m) after 1000000000000) at [1, 1], (lin2(h2m) after (10 ^ 30)) at [1, 1]]
ask [(hlin(hm) after 1) at [1, 1], (hlin(hm) after 4) at [1, 1], (hlin(hm) after 1000000000000) at [1, 1]]
ask ["A" + 1, "AB" + 0, "HoneySpeak" mod 1000000007]
st_t(a, b) = [[0, 0], [1, 99]]
dn_t(a, b) = (a at [0]) == 0
f_t(x) = x at 1
-- choice t_tup: verify until returns Tuple (always positional)
ask [f_t(until(st_t([1, 0], [0, 0]), dn_t)), f_t([[0, 0], [1, 99]]), [[10, 100], [20, 200]] at 1]
EOF
"$FINAL" "$TMPD/p5_2d.hny" "$TMPD/p5_2d.elf" 0 >/dev/null
chmod +x "$TMPD/p5_2d.elf"
t0="$(now_ms)"
"$TMPD/p5_2d.elf" > "$TMPD/p5_2d_nat.out"
t1="$(now_ms)"
H2D_MS=$((t1 - t0))
"$HNY" run "$TMPD/p5_2d.hny" --values > "$TMPD/p5_2d_hny.out"
cmp -s "$TMPD/p5_2d_nat.out" "$TMPD/p5_2d_hny.out" || { diff -u "$TMPD/p5_2d_hny.out" "$TMPD/p5_2d_nat.out"; die "v1.1.0 2D holding suite != ~/bin/hny!"; }

# Unmodified HoneySpeak Layer 7 api_ganita_proofs.hny universal proofs compiled natively!
if [[ -f "$HS_ROOT/src/unified/api_ganita_proofs.hny" ]]; then
  "$TMPD/ts_nat.elf" "$TMPD/hs46.hny" '[ag_sol_circle_7, ag_univ_even, ag_univ_fermat7, ag_univ_odd_sq8, ag_univ_no_sum2sq_3mod4]' "$TMPD/gan_min.hny" "$TMPD/gan.st" >/dev/null
  "$FINAL" "$TMPD/gan_min.hny" "$TMPD/gan.elf" 1 >/dev/null
  chmod +x "$TMPD/gan.elf"
  "$TMPD/gan.elf" > "$TMPD/gan_nat.out"
  "$HNY" run "$TMPD/gan_min.hny" --values > "$TMPD/gan_hny.out"
  cmp -s "$TMPD/gan_nat.out" "$TMPD/gan_hny.out" || { diff -u "$TMPD/gan_hny.out" "$TMPD/gan_nat.out"; die "v1.1.0 unmodified api_ganita_proofs.hny != ~/bin/hny!"; }
fi

check_rwall "range_rev"     "ask [5..3]"
check_rwall "range_big"     "ask [0..70000]"
check_rwall "square_bad"    "ask square(1)"
check_rwall "hex_neg2"      "ask hexagonal(0 - 2)"
check_rwall "blk6_2"        "ask block(6, 2)"
check_rwall "hex_odd_h"     "ask holding(hexagonal(2), [4, 3], 0)"
check_rwall "hold3_len"     "ask holding(square(2), [2, 2], [1, 2, 3])"
check_rwall "file_short"    "ask file(\"$TMPD/f8.bin\", [16, 1], 0)"
check_rwall "along_outside" "ask along(holding(square(2), [2, 2], 0), 0)"
check_rwall "here_outside"  "ask here"
check_rwall "pair_oob"      "ask [[10, 100], [20, 200]] at 99"
echo "[OK] Target 12 v1.1.0 2D Placed Holdings (square/hex/along/here/zero/lift/file/[a..b], 10^12 & 10^30 2D matrix jumps, api_ganita_proofs, HE-NLM-02, Tuples) == ~/bin/hny in ${H2D_MS}ms; 9/9 walls=3"

echo "=== [17/19] Target 13: v1.2.0 Inline Fast Paths, BigInt ratio/quotients/convergents, Native whole() CRT, Unmodified hx_movers_exact + lt_engine_clocks + mem_geom_ntt, Multi-Core 2D Holdings & 12 Walls ==="
cat > "$TMPD/p6_fib34.hny" <<'EOF'
fib(n) = [fib(n - 1) + fib(n - 2), n] at [n <= 1]
ask fib(34)
EOF
"$FINAL" "$TMPD/p6_fib34.hny" "$TMPD/p6_fib34.elf" 0 >/dev/null
chmod +x "$TMPD/p6_fib34.elf"
t0="$(now_ms)"
FIB34_OUT="$("$TMPD/p6_fib34.elf")"
t1="$(now_ms)"
FIB34_MS=$((t1 - t0))
[[ "$FIB34_OUT" == "5702887" ]] || die "v1.2.0 fib(34) mismatch: $FIB34_OUT"

cat > "$TMPD/p6_rat_wh.hny" <<'EOF'
b70 = 2 ^ 70
b96 = 2 ^ 96
ask ratio(6, 2)
ask ratio(6, 2) div 2
ask ratio(b70, 1)
ask ratio(b96 + 4, b96 + 2)
ask ratio(b70, 3) + ratio(b70, 6)
ask ratio(b70, 3) == ratio(2 ^ 71, 6)
ask ratio(b70, 3) < ratio(b70 + 1, 3)
ask ratio(b70, 3) ^ 2
ask ratio(3, 2) ^ 0
ask -ratio(b96, 3)
ask quotients(ratio(b96 + 3, 90))
ask convergents(ratio(b96 + 3, 90))
ask [b70 + ratio(1, 3), b70 * ratio(2, 3), b70 < ratio(b70 * 3 + 1, 3)]
w0 = whole([])
w1 = whole([[3, 2], [5, 3]])
w2 = whole([[4, 1], [6, 3]])
w3 = whole([[7, 0 - 2], [11, 13]])
w4 = whole([[12, 5], [18, 11], [30, 29]])
w5 = whole([[100000000000000000003, 7], [100000000000000000019, 13]])
w6 = whole(read(10, 7, 1))
w7 = whole(read(100, 2, 8))
w8 = whole([[7, read(10, 7, 1)], [5, 2]])
ask [w0 at "order", w0 at "number", w0 at "standing"]
ask [w1 at "order", w1 at "number", w1 at "standing"]
ask [w2 at "order", w2 at "number", w2 at "standing"]
ask [w3 at "order", w3 at "number", w3 at "standing"]
ask [w4 at "order", w4 at "number", w4 at "standing"]
ask [w5 at "order", w5 at "number", w5 at "standing"]
ask [w6 at "order", w6 at "number", w6 at "standing"]
ask [w7 at "order", w7 at "number", w7 at "standing"]
ask [w8 at "order", w8 at "number", w8 at "standing"]
EOF
"$FINAL" "$TMPD/p6_rat_wh.hny" "$TMPD/p6_rat_wh.elf" 0 >/dev/null
chmod +x "$TMPD/p6_rat_wh.elf"
"$TMPD/p6_rat_wh.elf" > "$TMPD/p6_rw_nat.out"
"$HNY" run "$TMPD/p6_rat_wh.hny" --values > "$TMPD/p6_rw_hny.out"
cmp -s "$TMPD/p6_rw_nat.out" "$TMPD/p6_rw_hny.out" || { diff -u "$TMPD/p6_rw_hny.out" "$TMPD/p6_rw_nat.out"; die "v1.2.0 BigInt ratio/whole != ~/bin/hny!"; }
cat > "$TMPD/p6_abs.hny" <<'EOF'
b96 = 2 ^ 96
ask [abs(ratio(0 - b96, 3)) == ratio(b96, 3), abs(0 - b96) == b96, abs(-42)]
EOF
"$FINAL" "$TMPD/p6_abs.hny" "$TMPD/p6_abs.elf" 0 >/dev/null
chmod +x "$TMPD/p6_abs.elf"
[[ "$("$TMPD/p6_abs.elf")" == "[1, 1, 42]" ]] || die "v1.2.0 BigInt ratio abs mismatch!"

if [[ -f "$HS_ROOT/src/unified/hx_movers_exact.hny" ]]; then
  "$TMPD/ts_nat.elf" "$TMPD/hs46.hny" '[hm_turn_about([28, 0 - 12], [0, 0], 15), hm_turn_about([28, 0 - 12], [0, 0], 105), hm_turn_about([100, 0], [0, 0], 36000045), hm_meet_bounce_1d(2, 3, 8, 0 - 1, 0, 10), hm_meet_bounce_2d(1, 2, 1, 2, 5, 4, 0 - 1, 1, 0, 0, 8, 8), hm_wh3(2, 3, 3, 5, 1)]' "$TMPD/hm_min.hny" "$TMPD/hm.st" >/dev/null
  "$FINAL" "$TMPD/hm_min.hny" "$TMPD/hm.elf" 1 >/dev/null
  chmod +x "$TMPD/hm.elf"
  "$TMPD/hm.elf" > "$TMPD/hm_nat.out"
  "$HNY" run "$TMPD/hm_min.hny" --values > "$TMPD/hm_hny.out"
  cmp -s "$TMPD/hm_nat.out" "$TMPD/hm_hny.out" || { diff -u "$TMPD/hm_hny.out" "$TMPD/hm_nat.out"; die "v1.2.0 unmodified hx_movers_exact.hny != ~/bin/hny!"; }
fi
if [[ -f "$HS_ROOT/src/unified/lt_engine_clocks.hny" && -f "$HS_ROOT/src/unified/mem_geom_ntt.hny" ]]; then
  "$TMPD/ts_nat.elf" "$TMPD/hs46.hny" '[le_true_size([[3, 2], [5, 3], [7, 2]]), le_reach([[3, 2], [5, 3], [7, 2]]), mg_join(193, 17, 257, 42), mg_idem(193, 257)]' "$TMPD/clmg_min.hny" "$TMPD/clmg.st" >/dev/null
  "$FINAL" "$TMPD/clmg_min.hny" "$TMPD/clmg.elf" 1 >/dev/null
  chmod +x "$TMPD/clmg.elf"
  "$TMPD/clmg.elf" > "$TMPD/clmg_nat.out"
  "$HNY" run "$TMPD/clmg_min.hny" --values > "$TMPD/clmg_hny.out"
  cmp -s "$TMPD/clmg_nat.out" "$TMPD/clmg_hny.out" || { diff -u "$TMPD/clmg_hny.out" "$TMPD/clmg_nat.out"; die "v1.2.0 unmodified lt_engine_clocks/mem_geom_ntt != ~/bin/hny!"; }
fi

cat > "$TMPD/p6_mt.hny" <<'EOF'
ws(a, n) = [((a * 1103515245 + 12345) mod 2147483647), n - 1]
wd(a, n) = n == 0
-- choice work4: bounded pixel hash kernel
work4(a, n) = until(ws(a, n), wd) at 0
r_t0(g) = work4(g + (here at [0]) * 7 + (here at [1]) * 13 + along(g, 0), 4) mod 1000003
r_bg(g) = (2 ^ 70) + (g + (here at [0]) * 1000 + (here at [1])) * 1000000007
g240 = holding(square(2), [240, 180], 1)
g64  = holding(square(2), [64, 64], 3)
ask total(r_t0(g240) after 1)
ask total(r_t0(g240) after 2)
ask total(r_bg(g64) after 1)
EOF
"$FINAL" "$TMPD/p6_mt.hny" "$TMPD/p6_mt.elf" 1 >/dev/null
chmod +x "$TMPD/p6_mt.elf"
"$TMPD/p6_mt.elf" > "$TMPD/p6_mt_nat.out"
"$HNY" run "$TMPD/p6_mt.hny" --values > "$TMPD/p6_mt_hny.out"
cmp -s "$TMPD/p6_mt_nat.out" "$TMPD/p6_mt_hny.out" || { diff -u "$TMPD/p6_mt_hny.out" "$TMPD/p6_mt_nat.out"; die "v1.2.0 multi-core 2D holding != ~/bin/hny!"; }
for rep in 1 2 3 4 5; do
  "$TMPD/p6_mt.elf" > "$TMPD/p6_mt_rep_${rep}.out"
  cmp -s "$TMPD/p6_mt_nat.out" "$TMPD/p6_mt_rep_${rep}.out" || die "v1.2.0 multi-core repeatability failed on run $rep"
done

cat > "$TMPD/p6_mt400.hny" <<'EOF'
step_r(a, n) = [step_r((a * 1103515245 + 12345) mod 2147483647, n - 1), a] at [n == 0]
r400(g) = step_r(g + (here at [0]) * 7 + (here at [1]) * 13, 400) mod 1000003
g = holding(square(2), [240, 180], 1)
ask total(r400(g) after 1)
EOF
cat > "$TMPD/p6_st400.hny" <<'EOF'
step_r(a, n) = [step_r((a * 1103515245 + 12345) mod 2147483647, n - 1), a] at [n == 0]
r400(g) = step_r(g + (here at [0]) * 7 + (here at [1]) * 13, 400) mod 1000003
g = holding(square(2), [10800, 4], 1)
ask total(r400(g) after 1)
EOF
"$FINAL" "$TMPD/p6_mt400.hny" "$TMPD/p6_mt400.elf" 0 >/dev/null
"$FINAL" "$TMPD/p6_st400.hny" "$TMPD/p6_st400.elf" 0 >/dev/null
chmod +x "$TMPD/p6_mt400.elf" "$TMPD/p6_st400.elf"
t0="$(now_ms)"; MT400_OUT="$("$TMPD/p6_mt400.elf")"; t1="$(now_ms)"; MT400_MS=$((t1 - t0))
t2="$(now_ms)"; ST400_OUT="$("$TMPD/p6_st400.elf")"; t3="$(now_ms)"; ST400_MS=$((t3 - t2))
[[ "$MT400_OUT" == "21646389484" && "$ST400_OUT" == "21586804161" ]] || die "v1.2.0 400-step 2D grid output mismatch"
(( MT400_MS * 2 < ST400_MS )) || die "v1.2.0 multi-core 2D speedup unexpectedly low: MT=${MT400_MS}ms ST=${ST400_MS}ms"

check_rwall "whole_incons"   "ask whole([[4, 1], [6, 2]])"
check_rwall "whole_m0"       "ask whole([[0, 0]])"
check_rwall "whole_mneg"     "ask whole([[0 - 3, 1]])"
check_rwall "whole_pair3"    "ask whole([[3, 2], [5, 1, 0]])"
check_rwall "whole_scalar"   "ask whole(5)"
check_rwall "ratio_big_den0" "ask ratio(10 ^ 30, 0)"
check_rwall "ratio_div"      "ask ratio(1, 2) div 1"
check_rwall "ratio_mod"      "ask ratio(1, 2) mod 1"
check_rwall "ratio_negpow"   "ask ratio(1, 2) ^ (0 - 1)"
check_rwall "at_oob_hi"      "xs = [10, 20]; ask xs at [5]"
check_rwall "at_oob_lo"      "xs = [10, 20]; ask xs at [0 - 1]"
check_rwall "mt_worker_wall" "rw(g) = [g + 1, 1 div 0] at [((here at [0]) == 120) * ((here at [1]) == 90)]; g = holding(square(2), [240, 180], 1); ask total(rw(g) after 1)"
echo "[OK] Target 13 v1.2.0 verified: fib34=${FIB34_MS}ms, BigInt ratio/quotients/convergents/whole()==hny, unmodified hx_movers_exact+lt_engine_clocks+mem_geom_ntt==hny, MT 240x180 5x repeatable & ${MT400_MS}ms vs ST ${ST400_MS}ms, 12/12 walls=3"

echo "=== [18/19] Target 14: v1.3.0 TCO, Pow-2 div/mod, Persistent Multi-Arity Pool, sign/divisors/digital_root, Unmodified lt_engine_clocks le_day/le_mem_day, Bilingual Deva==IAST ELF & 16 Walls ==="
# 14a. Self-Tail-Call Optimization (TCO): O(1) stack on 1,000,000 depth + nested bilingual conditionals + non-tail + mutual recursion
cat > "$TMPD/p7_tco.hny" <<'EOF'
sum_tail(n, acc) = [sum_tail(n - 1, acc + n), acc] at [n == 0]
sum_bi(n, acc) = यदि n == 0 तर्हि acc अन्यथा sum_bi(n - 1, acc + n)
collatz(n, st) = यदि n == 1 तर्हि st अन्यथा यदि n mod 2 == 0 तर्हि collatz(n div 2, st + 1) अन्यथा collatz(3 * n + 1, st + 1)
fact(n) = यदि n <= 1 तर्हि 1 अन्यथा n * fact(n - 1)
is_ev(n) = यदि n == 0 तर्हि 1 अन्यथा is_od(n - 1)
is_od(n) = यदि n == 0 तर्हि 0 अन्यथा is_ev(n - 1)
ask sum_tail(1000000, 0)
ask sum_bi(1000000, 0)
ask [collatz(27, 0), fact(12), is_ev(100), is_od(100)]
EOF
"$FINAL" "$TMPD/p7_tco.hny" "$TMPD/p7_tco.elf" 0 >/dev/null
chmod +x "$TMPD/p7_tco.elf"
t0="$(now_ms)"; TCO_OUT="$("$TMPD/p7_tco.elf")"; t1="$(now_ms)"; SUM1M_MS=$((t1 - t0))
TCO_EXP=$(printf '500000500000\n500000500000\n[111, 479001600, 1, 0]')
[[ "$TCO_OUT" == "$TCO_EXP" ]] || die "v1.3.0 TCO mismatch: $TCO_OUT"
(( SUM1M_MS < 50 )) || die "v1.3.0 TCO 2x1M tail calls too slow: ${SUM1M_MS}ms"

# 14b. Exact Power-of-2 Constant div & mod Strength Reduction (pos, neg, boundary 2^28, BigInt, Text, 2D Cell View)
cat > "$TMPD/p7_pow2.hny" <<'EOF'
b80 = 2 ^ 80
ask [7 div 4, 7 mod 4, (0 - 7) div 4, (0 - 7) mod 4, (0 - 8) div 4, (0 - 8) mod 4, (0 - 1) div 2, (0 - 1) mod 2, 0 div 2, 0 mod 2]
ask [536870911 div 268435456, 536870911 mod 268435456, (0 - 536870911) div 268435456, (0 - 536870911) mod 268435456]
ask [(b80 + 7) div 4, (b80 + 7) mod 4, (0 - (b80 + 7)) div 4, (0 - (b80 + 7)) mod 4, "a" div 4, "a" mod 4]
r_p2(g) = (along(g, 0) div 4) + (along(g, 1) mod 8)
g4 = holding(square(2), [4, 4], [0..15])
ask total(r_p2(g4) after 1)
EOF
"$FINAL" "$TMPD/p7_pow2.hny" "$TMPD/p7_pow2.elf" 0 >/dev/null
chmod +x "$TMPD/p7_pow2.elf"
"$TMPD/p7_pow2.elf" > "$TMPD/p7_pow2_nat.out"
"$HNY" run "$TMPD/p7_pow2.hny" --values > "$TMPD/p7_pow2_hny.out"
cmp -s "$TMPD/p7_pow2_nat.out" "$TMPD/p7_pow2_hny.out" || { diff -u "$TMPD/p7_pow2_hny.out" "$TMPD/p7_pow2_nat.out"; die "v1.3.0 pow2 div/mod != ~/bin/hny!"; }

# 14c. Persistent 7-Worker Thread Pool & Multi-Arity Parallel 2D Holdings (after 8, after 32, arity==2, mixed arity==3, BigInt, 5x repeatability & speedup)
cat > "$TMPD/p7_a8.hny" <<'EOF'
r1(g) = (g * 3 + along(g, 0) + along(g, 1) + (here at [0]) + (here at [1])) mod 1000003
g = holding(square(2), [128, 128], 1)
ask total(r1(g) after 8)
EOF
cat > "$TMPD/p7_a32.hny" <<'EOF'
r1(g) = (g * 3 + along(g, 0) + along(g, 1) + (here at [0]) + (here at [1])) mod 1000003
g = holding(square(2), [128, 128], 1)
ask total(r1(g) after 32)
EOF
"$FINAL" "$TMPD/p7_a8.hny" "$TMPD/p7_a8.elf" 0 >/dev/null
"$FINAL" "$TMPD/p7_a32.hny" "$TMPD/p7_a32.elf" 0 >/dev/null
chmod +x "$TMPD/p7_a8.elf" "$TMPD/p7_a32.elf"
t0="$(now_ms)"; A8_OUT="$("$TMPD/p7_a8.elf")"; t1="$(now_ms)"; MT_A8_MS=$((t1 - t0))
t2="$(now_ms)"; A32_OUT="$("$TMPD/p7_a32.elf")"; t3="$(now_ms)"; MT_A32_MS=$((t3 - t2))
A8_HNY="$("$HNY" run "$TMPD/p7_a8.hny" --values | tr -d '[:space:]')"
[[ "$A8_OUT" == "$A8_HNY" ]] || die "v1.3.0 after 8 mismatch: nat=$A8_OUT hny=$A8_HNY"
for rep in 1 2 3 4 5; do
  [[ "$("$TMPD/p7_a8.elf")" == "$A8_OUT" ]] || die "v1.3.0 after 8 repeatability failed on run $rep"
  [[ "$("$TMPD/p7_a32.elf")" == "$A32_OUT" ]] || die "v1.3.0 after 32 repeatability failed on run $rep"
done

cat > "$TMPD/p7_ar2_mt.hny" <<'EOF'
ws(x, n) = [((x * 1103515245 + 12345) mod 2147483647), n - 1]
wd(x, n) = n == 0
-- choice wk: bounded cell hash
wk(x, n) = until(ws(x, n), wd) at 0
r2(a, b) = [wk(a + along(b, 0) + (here at [0]), 100) mod 1000003, wk(b + along(a, 1) + (here at [1]), 100) mod 1000003]
g1 = holding(square(2), [128, 128], 1)
g2 = holding(square(2), [128, 128], 2)
res = r2(g1, g2) after 4
ask [total(res at 0), total(res at 1)]
EOF
cat > "$TMPD/p7_ar2_st.hny" <<'EOF'
ws(x, n) = [((x * 1103515245 + 12345) mod 2147483647), n - 1]
wd(x, n) = n == 0
-- choice wk: bounded cell hash
wk(x, n) = until(ws(x, n), wd) at 0
r2(a, b) = [wk(a + along(b, 0) + (here at [0]), 100) mod 1000003, wk(b + along(a, 1) + (here at [1]), 100) mod 1000003]
g1 = holding(square(2), [4096, 4], 1)
g2 = holding(square(2), [4096, 4], 2)
res = r2(g1, g2) after 4
ask [total(res at 0), total(res at 1)]
EOF
"$FINAL" "$TMPD/p7_ar2_mt.hny" "$TMPD/p7_ar2_mt.elf" 1 >/dev/null
"$FINAL" "$TMPD/p7_ar2_st.hny" "$TMPD/p7_ar2_st.elf" 1 >/dev/null
chmod +x "$TMPD/p7_ar2_mt.elf" "$TMPD/p7_ar2_st.elf"
t0="$(now_ms)"; AR2_MT_OUT="$("$TMPD/p7_ar2_mt.elf")"; t1="$(now_ms)"; MT_AR2_MS=$((t1 - t0))
t2="$(now_ms)"; AR2_ST_OUT="$("$TMPD/p7_ar2_st.elf")"; t3="$(now_ms)"; ST_AR2_MS=$((t3 - t2))
(( MT_AR2_MS * 2 < ST_AR2_MS )) || die "v1.3.0 multi-arity pool speedup unexpectedly low: MT=${MT_AR2_MS}ms ST=${ST_AR2_MS}ms"
for rep in 1 2 3 4 5; do
  [[ "$("$TMPD/p7_ar2_mt.elf")" == "$AR2_MT_OUT" ]] || die "v1.3.0 arity==2 repeatability failed on run $rep"
done

cat > "$TMPD/p7_pool_mix.hny" <<'EOF'
r1(a) = (a * 2 + along(a, 0) + (here at [0])) mod 997
r2(a, b) = [(a + along(b, 0) + (here at [0])) mod 997, (b * 3 + along(a, 1) + (here at [1])) mod 997]
r3(a, b, k) = [(a + b + k + (here at [0])) mod 997, (b + along(a, 2) + k) mod 997, k]
rbig(a, b) = [(2 ^ 70) + a + (here at [0]), (2 ^ 71) + b + (here at [1])]
g1 = holding(square(2), [64, 64], 3)
g2 = holding(square(2), [64, 64], 5)
p1 = r1(g1) after 3
p2 = r2(g1, g2) after 3
p3 = r3(g1, g2, 11) after 2
pb = rbig(g1, g2) after 1
ask total(p1)
ask [total(p2 at 0), total(p2 at 1)]
ask [total(p3 at 0), total(p3 at 1), p3 at 2]
ask [total(pb at 0), total(pb at 1)]
EOF
"$FINAL" "$TMPD/p7_pool_mix.hny" "$TMPD/p7_pool_mix.elf" 0 >/dev/null
chmod +x "$TMPD/p7_pool_mix.elf"
"$TMPD/p7_pool_mix.elf" > "$TMPD/p7_pm_nat.out"
"$HNY" run "$TMPD/p7_pool_mix.hny" --values > "$TMPD/p7_pm_hny.out"
cmp -s "$TMPD/p7_pm_nat.out" "$TMPD/p7_pm_hny.out" || { diff -u "$TMPD/p7_pm_hny.out" "$TMPD/p7_pm_nat.out"; die "v1.3.0 mixed-arity/BigInt pool != ~/bin/hny!"; }

# 14d. Number-Theory Intrinsics (#79 sign, #80 divisors, #81 digital_root) + Unmodified lt_engine_clocks.hny le_day/le_mem_day
cat > "$TMPD/p7_nt.hny" <<'EOF'
b90 = 2 ^ 90
ask [sign(-42), sign(0), sign(42), sign(b90), sign(0 - b90), sign(ratio(-5, 7)), sign(ratio(5, 7)), sign(ratio(0 - b90, 3))]
ask [sign(""), sign(text([0, 0])), sign("a")]
ask sign(holding(square(2), [2, 2], [0 - 3, 0, 5, 0 - 1]))
ask [divisors(1), divisors(12), divisors(36), divisors(97), divisors(ratio(6, 2)), divisors("a")]
ask [length(divisors(65536)), length(divisors(1000000)), divisors(65536) at [16]]
ask [digital_root(0, 10), digital_root(9, 10), digital_root(18, 10), digital_root(12345, 10), digital_root(255, 16), digital_root(255, 2)]
ask [digital_root(2 ^ 100, 10), digital_root(10 ^ 40 + 7, 10), digital_root(2 ^ 80, 1000000), digital_root("a", 10), digital_root(97, "a")]
EOF
"$FINAL" "$TMPD/p7_nt.hny" "$TMPD/p7_nt.elf" 0 >/dev/null
chmod +x "$TMPD/p7_nt.elf"
"$TMPD/p7_nt.elf" > "$TMPD/p7_nt_nat.out"
"$HNY" run "$TMPD/p7_nt.hny" --values > "$TMPD/p7_nt_hny.out"
cmp -s "$TMPD/p7_nt_nat.out" "$TMPD/p7_nt_hny.out" || { diff -u "$TMPD/p7_nt_hny.out" "$TMPD/p7_nt_nat.out"; die "v1.3.0 sign/divisors/digital_root != ~/bin/hny!"; }

if [[ -f "$HS_ROOT/src/unified/lt_engine_clocks.hny" ]]; then
  "$TMPD/ts_nat.elf" "$TMPD/hs46.hny" '[le_day(193), le_day(257), le_mem_day([193, 257]), le_true_size([[3, 2], [5, 3]])]' "$TMPD/lt_day.hny" "$TMPD/lt_day.st" >/dev/null
  "$FINAL" "$TMPD/lt_day.hny" "$TMPD/lt_day.elf" 1 >/dev/null
  chmod +x "$TMPD/lt_day.elf"
  "$TMPD/lt_day.elf" > "$TMPD/lt_day_nat.out"
  "$HNY" run "$TMPD/lt_day.hny" --values > "$TMPD/lt_day_hny.out"
  cmp -s "$TMPD/lt_day_nat.out" "$TMPD/lt_day_hny.out" || { diff -u "$TMPD/lt_day_hny.out" "$TMPD/lt_day_nat.out"; die "v1.3.0 unmodified lt_engine_clocks le_day/le_mem_day != ~/bin/hny!"; }
  [[ "$(tr -d '[:space:]' < "$TMPD/lt_day_nat.out")" == "[12,2,12,8]" ]] || die "v1.3.0 lt_engine_clocks unexpected value"
fi

# 14e. Bilingual Sanskrit Surface Syntax (यदि...तर्हि...अन्यथा + all 11 Sanskrit builtin aliases: Deva == IAST SHA-256 ELF Identity == English hny)
cat > "$TMPD/p7_bi_deva.hny" <<'EOF'
कार्यम् योगः(n, acc) = यदि n == 0 तर्हि acc अन्यथा योगः(n - 1, acc + n)
कार्यम् नियमः(u) = यदि (अत्र at [0]) == 0 तर्हि u + अनुदिशम्(u, 0) अन्यथा u * 2 + शून्यम्(u)
g = धारणम्(square(2), [4, 4], [1..16])
पृच्छ [योगः(100000, 0), सम्पूर्णम्([[3, 2], [5, 3]]) at "number", अनुपातः(6, 4), दैर्घ्यम्(भाजकाः(36)), चिह्नम्(0 - 7) + 2, सम्पूर्णम्(उन्नयनम्(read(1, 5, 1))) at "number", कुलम्(नियमः(g) अनन्तरम् 2)]
EOF
cat > "$TMPD/p7_bi_iast.hny" <<'EOF'
kāryam योगः(n, acc) = yadi n == 0 tarhi acc anyathā योगः(n - 1, acc + n)
kāryam नियमः(u) = yadi (atra at [0]) == 0 tarhi u + anudiśam(u, 0) anyathā u * 2 + śūnyam(u)
g = dhāraṇam(square(2), [4, 4], [1..16])
pṛccha [योगः(100000, 0), sampūrṇam([[3, 2], [5, 3]]) at "number", anupātaḥ(6, 4), dairghyam(bhājakāḥ(36)), cihnam(0 - 7) + 2, sampūrṇam(unnayanam(read(1, 5, 1))) at "number", kulam(नियमः(g) anantaram 2)]
EOF
cat > "$TMPD/p7_bi_en.hny" <<'EOF'
rule_b(u) = [u * 2 + zero(u), u + along(u, 0)] at [(here at [0]) == 0]
g = holding(square(2), [4, 4], [1..16])
ask [100000 * 100001 div 2, whole([[3, 2], [5, 3]]) at "number", ratio(6, 4), length(divisors(36)), sign(0 - 7) + 2, whole(lift(read(1, 5, 1))) at "number", total(rule_b(g) after 2)]
EOF
"$FINAL" "$TMPD/p7_bi_deva.hny" "$TMPD/p7_bi_deva.elf" 0 >/dev/null
"$FINAL" "$TMPD/p7_bi_iast.hny" "$TMPD/p7_bi_iast.elf" 0 >/dev/null
chmod +x "$TMPD/p7_bi_deva.elf" "$TMPD/p7_bi_iast.elf"
cmp -s "$TMPD/p7_bi_deva.elf" "$TMPD/p7_bi_iast.elf" || die "v1.3.0 bilingual Deva != IAST ELF binary!"
BI_OUT="$("$TMPD/p7_bi_deva.elf")"
BI_HNY="$("$HNY" run "$TMPD/p7_bi_en.hny" --values)"
[[ "$BI_OUT" == "$BI_HNY" && "$BI_OUT" == "[5000050000, 8, 3/2, 9, 1, 1, 556]" ]] || die "v1.3.0 bilingual output mismatch: nat='$BI_OUT' hny='$BI_HNY'"

# 14f. 16 v1.3.0 Runtime Walls (ALL must exit 3!)
check_rwall "sign_list"      "ask sign([1])"
check_rwall "sign_staged"    "ask sign(read(10, 7, 1))"
check_rwall "sign_h1d"       "ask sign(holding(4, [1]))"
check_rwall "div_zero"       "ask divisors(0)"
check_rwall "div_neg"        "ask divisors(0 - 12)"
check_rwall "div_ratio"      "ask divisors(ratio(1, 2))"
check_rwall "div_huge"       "ask divisors(1000000000001)"
check_rwall "div_list"       "ask divisors([1])"
check_rwall "dr_neg"         "ask digital_root(0 - 1, 10)"
check_rwall "dr_bigneg"      "ask digital_root(0 - (2 ^ 100), 10)"
check_rwall "dr_base1"       "ask digital_root(5, 1)"
check_rwall "dr_base0"       "ask digital_root(5, 0)"
check_rwall "dr_baseneg"     "ask digital_root(5, 0 - 2)"
check_rwall "dr_basehuge"    "ask digital_root(5, 1000001)"
check_rwall "dr_ratio"       "ask digital_root(ratio(1, 2), 10)"
check_rwall "ar2_wkr_wall"   "rw2(a, b) = यदि ((here at [0]) == 64) * ((here at [1]) == 64) तर्हि [1 div 0, b] अन्यथा [a + 1, b + 1]; g1 = holding(square(2), [128, 128], 1); g2 = holding(square(2), [128, 128], 2); ask total((rw2(g1, g2) after 1) at 0)"
echo "[OK] Target 14 v1.3.0 verified: TCO 2x1M=${SUM1M_MS}ms, pow2==hny, pool after8=${MT_A8_MS}ms after32=${MT_A32_MS}ms arity2=${MT_AR2_MS}ms vs ST=${ST_AR2_MS}ms (5x repeatable), sign/divisors/digital_root+lt_engine_clocks==hny, Deva==IAST SHA-256 ELF, 16/16 walls=3"

echo "=== [19/19] Planted-Fault Refusal (17 Compile-Time Negative Tests) ==="
check_fault() {
  local name="$1" code="$2" src="$3"
  printf '%s\n' "$src" > "$TMPD/flt_${name}.hny"
  rm -f "$TMPD/flt_${name}.elf"
  local rc=0
  "$FINAL" "$TMPD/flt_${name}.hny" "$TMPD/flt_${name}.elf" 0 >"$TMPD/flt_${name}.out" 2>"$TMPD/flt_${name}.err" || rc=$?
  [[ "$rc" -eq 3 ]] || die "fault $name expected exit 3, got rc=$rc"
  [[ ! -e "$TMPD/flt_${name}.elf" ]] || die "fault $name should NOT have written an ELF!"
  local emsg
  emsg="$(tr -d '\r\n' < "$TMPD/flt_${name}.err")"
  [[ -n "$emsg" ]] || emsg="$(tr -d '\r\n' < "$TMPD/flt_${name}.out")"
  [[ "$emsg" == "COMPILE_ERR $code" ]] || die "fault $name expected 'COMPILE_ERR $code', got '$emsg'"
  echo "  [fault refused ok] $name -> rc=$rc msg='$emsg' no_elf=1"
}
check_fault "unannotated_until" 2 "ask until(step(0), done)"
check_fault "undef_fn"          6 "ask ghost_fn(5)"
check_fault "arity_mismatch"    7 "sq(x) = x * x; ask sq(1, 2)"
check_fault "undef_var"         8 "ask no_such_var + 1"
check_fault "dup_fn"            3 "f(x) = x; f(x) = x + 1; ask f(1)"
check_fault "syntax_err"        1 "ask 1 + * 2"
check_fault "bytes_0arg"        6 "ask bytes()"
check_fault "bytes_3arg"        6 "ask bytes(1, 2, 3)"
check_fault "whole_0arg"        6 "ask whole()"
check_fault "whole_2arg"        6 "ask whole(1, 2)"
check_fault "sign_0arg"         6 "ask sign()"
check_fault "sign_2arg"         6 "ask sign(1, 2)"
check_fault "divisors_0arg"     6 "ask divisors()"
check_fault "digroot_1arg"      6 "ask digital_root(10)"
check_fault "yadi_no_then"      1 "ask यदि 1 > 0"
check_fault "yadi_no_else"      1 "ask यदि 1 > 0 तर्हि 2"
check_fault "stray_anyatha"     1 "ask 1 अन्यथा 2"

echo "================================================================="
echo "ALL_BOOTSTRAP_V130_CHECKS_PASSED: S2==S3=$SHA2 (${SZ2}B) S1->S2=${S1_TO_2_MS}ms S2->S3=${S2_TO_3_MS}ms fib34=${FIB34_MS}ms sum1m=${SUM1M_MS}ms mt_a8=${MT_A8_MS}ms mt_a32=${MT_A32_MS}ms mt_ar2=${MT_AR2_MS}ms/st=${ST_AR2_MS}ms mt400=${MT400_MS}ms/st=${ST400_MS}ms ts=${TS_CMP_MS}ms sandhi=${SANDHI_CMP_MS}ms meter=${METER_CMP_MS}ms rupa=${RUPA_CMP_MS}ms L4=${L4_CMP_MS}ms/${L4_RUN_MS}ms L10=${L10A_CMP_MS}ms/${L10B_CMP_MS}ms L11=${L11_CMP_MS}ms/${L11_RUN_MS}ms L12=${L12_CMP_MS}ms/${L12_RUN_MS}ms hj12=${HJ_MS}ms h2d=${H2D_MS}ms sil=${SIL_CMP_MS}ms(${SIL_CHECKS}/${SIL_CHECKS}+17disp) wit=${WIT_CMP_MS}ms graphify=${GR_CMP_MS}ms/${GR_RUN_MS}ms faults=17/17"
echo "================================================================="
