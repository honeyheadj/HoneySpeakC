#!/usr/bin/env bash
# HoneySpeakC v0.9.0 Self-Hosting 3-Stage Bootstrap, Native Witness, Native Graphify & Layers 1-12 Verifier
# File: /home/kingchipo/AGDEV/honeyspeakc/tests/verify_bootstrap.sh
# 100% Pure Bash + POSIX awk + Pure-HoneySpeak native ELFs (0 Rust/C/C++/LLVM/Python/JS).
# Usage: ./tests/verify_bootstrap.sh [--rebuild-stage0]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
HS_ROOT="${HONEYSPEAK_ROOT:-/home/kingchipo/AGDEV/honeyspeak}"
HSW_ROOT="${HONEYSWARM_ROOT:-/home/kingchipo/AGDEV/HoneySwarm}"
SNAP_CLI="${HSC_STAGE0_CLI:-$ROOT/honeyspeakc.sh}"
SEED_ELF="${HSC_STAGE0_ELF:-/tmp/hsc_v080_seed.elf}"

REBUILD_S0=0
if [[ "${1:-}" == "--rebuild-stage0" ]]; then
  REBUILD_S0=1
fi

TMPD="$(mktemp -d "/tmp/hsc_v9_agent1_verify_${$}_XXXXXX")"
trap 'rm -rf "${TMPD:-}"' EXIT

die() { echo "BOOTSTRAP_VERIFY_FAIL: $*" >&2; exit 1; }
now_ms() { date +%s%3N; }

S1="$ROOT/out/hsc_compile_s1.elf"
S2="$ROOT/out/hsc_compile_s2.elf"
S3="$ROOT/out/hsc_compile_s3.elf"
FINAL="$ROOT/out/hsc_compile.elf"
PROG="$ROOT/progs/hsc_compiler.hny"

echo "=== [1/14] Pre-Run Prediction Sheets (23, 25, 27) & Zero-Slow-Stepping Audit ==="
(cd "$ROOT" && sha256sum -c tests/23_self_host_bootstrap.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/25_self_host_v080_full.pred.sha256)
(cd "$ROOT" && sha256sum -c tests/27_v090_gcd_witness_graphify.pred.sha256)
for sp in "$PROG" "$ROOT/progs/treeshaker.hny" "$ROOT/progs/graphify.hny"; do
  SA_OUT="$("$ROOT/audit_stepping.sh" --strict --c7-check "$sp")"
  echo "$SA_OUT"
  grep -q 'unlabelled_until=0 c7_verified=1 status=CLEAN' <<< "$SA_OUT" || die "stepping audit not CLEAN: $sp"
done

echo "=== [2/14] Stage 0 -> Stage 1 -> Stage 2 -> Stage 3 Fixed-Point Bootstrap ==="
mkdir -p "$ROOT/out"
if (( REBUILD_S0 == 1 )) || [[ ! -x "$S1" ]]; then
  t0="$(now_ms)"
  if [[ -x "$SEED_ELF" ]]; then
    S0_MSG="$("$SEED_ELF" "$PROG" "$S1" 0)"
    chmod +x "$S1"
    grep -q '^COMPILE_OK ' <<< "$S0_MSG" || die "Seed Stage0->S1 failed: $S0_MSG"
    t1="$(now_ms)"
    echo "STAGE0_SEED_TO_S1: $S0_MSG seed=$SEED_ELF elapsed_ms=$((t1 - t0))"
  else
    [[ -x "$SNAP_CLI" ]] || die "Stage-0 CLI not found: $SNAP_CLI"
    HSC_COMPILE_ENGINE=hny "$SNAP_CLI" compile "$PROG" -o "$S1"
    t1="$(now_ms)"
    echo "STAGE0_HNY_TO_S1_MS=$((t1 - t0)) bytes=$(stat -c '%s' "$S1")"
  fi
else
  echo "STAGE0_S1_REUSED: path=$S1 bytes=$(stat -c '%s' "$S1") sha256=$(sha256sum "$S1" | awk '{print $1}')"
fi

t0="$(now_ms)"
S2_MSG="$("$S1" "$PROG" "$S2" 0)"
t1="$(now_ms)"
chmod +x "$S2"
S1_TO_2_MS=$((t1 - t0))
grep -q '^COMPILE_OK ' <<< "$S2_MSG" || die "Stage 1->2 bad output: $S2_MSG"
echo "STAGE1_TO_S2: $S2_MSG elapsed_ms=$S1_TO_2_MS"

t0="$(now_ms)"
S3_MSG="$("$S2" "$PROG" "$S3" 0)"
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

echo "=== [3/14] Target 1: Native Compilation of progs/treeshaker.hny & 5 MiB Unified Bundle SHA-256 ==="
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
cat "$SWARM_BUNDLE" "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" "$ROOT/src/hsc_native_x86.hny" > "$TMPD/u5m.hny"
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

echo "=== [4/14] Target 2: Layer 1 Unmodified core.hny External Sandhi (78 defs, 5 families + chk64 wall=3) ==="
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

echo "=== [5/14] Target 3: Layer 2 Unmodified Anustubh Meter (58 defs, allow_until=1) ==="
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

echo "=== [6/14] Target 4: Layer 3 Unmodified rupa_engine.hny (lat/noun/form/passive, Deva==IAST) ==="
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

echo "=== [7/14] Target 5: Layer 4 Unmodified paricaya_any (743 defs, 0-arg memo + growable heap, bit-exact vs honeyspeak.sh word) ==="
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

echo "=== [8/14] Target 6: Layer 10 Unmodified nsa_msg_digest_hex/agree AND snd_pcm_dict (sd_dial_c2 + sd_anustubh_weights) ==="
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

echo "=== [9/14] Target 7: Layer 11 world_export.hny (WGSL/GLSL/USDA) & Layer 12 world_esfr.hny (4D-ESFR WGSL) ==="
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

echo "=== [10/14] Target 8a: Phase 1 + Phase 2 General Programs & Bilingual Deva == IAST ==="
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

echo "=== [11/14] Target 8b: Tag-3 v0.8.0/v0.9.0 Unit Suite (incl. #48 gcd & #49 lcm), Growable-Heap Stress & Runtime Walls ==="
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
ask [gcd(0, 0), gcd(0, 7), gcd(7, 0), gcd(48, 18), gcd(-48, 18), gcd(48, -18), gcd(-48, -18)]
ask [lcm(0, 0), lcm(0, 7), lcm(7, 0), lcm(12, 18), lcm(-12, 18), lcm(12, -18), lcm(-12, -18), lcm(1000000000000, 1000000000000), lcm(100000000000, 150000000000)]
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
P3_EXP=$(printf '[2/3, -7/3, -5/2, 2, 3, 5, 1]\n[5/6, 2/3, 3/2, -3/5]\n[1, 1, 1, 1, 1, 1]\n[[5], [0], [-5], [2, 3], [-3, 1, 2], [0, 2, 3], [-1, 2], [3, 7, 16]]\n[[5], [2, 7/3], [-3, -2, -7/3], [0, 1/2, 3/7], [3, 22/7, 355/113]]\n[12345, -42, 255, 255, 0, 0, 1, 2, 3]\n[0, 7, 7, 6, 6, 6, 6]\n[0, 0, 0, 36, 36, 36, 36, 1000000000000, 300000000000]\n%s\n%s\n[[1, 2, 3, 0], [1, 2, 3, 0], 1, 3, 0, 4, 6]\n[[0, 1, 2, 3], [2, 3, 0, 1], [1, 3, 5, 3], [2, 4, 6, 0], [-1, -2, -3, 0], [1, 2, 3, 0]]\n[119627, 120651, 121571, 122595]\n66' "$SHA_EMP" "$SHA_ABC")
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
check_rwall "gcd_str"       'ask gcd("a", 2)'
check_rwall "gcd_list"      "ask gcd([1], 2)"
check_rwall "gcd_rat"       "ask gcd(ratio(1, 2), 2)"
check_rwall "lcm_str"       'ask lcm(2, "b")'
check_rwall "lcm_list"      "ask lcm(2, [1])"
check_rwall "lcm_rat"       "ask lcm(2, ratio(1, 2))"
echo "[OK] Target 8b v0.9.0 49-routine runtime (ratio/quotients/convergents/read2/gcd/lcm/digest/holding/after/holding_jump 10^12 in ${HJ_MS}ms, 384 MiB growable heap, bilingual अनन्तरम्==anantaram, 11/11 runtime walls=3)"

echo "=== [12/14] Target 9: Unmodified C13 32-Family Witness Compiler (out/hsc_witness.elf) ==="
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
WIT_ELF="$ROOT/out/hsc_witness.elf"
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
echo "[OK] Target 9 out/hsc_witness.elf compiled in ${WIT_CMP_MS}ms ($WIT_CMSG, stats=$(tr -d '\n' < "$TMPD/wit_shaken.st")); Deva==IAST==--file==hny + fault refused"

echo "=== [13/14] Target 10: Self-Hosted Native Unified Graphify Builder (progs/graphify.hny -> out/hsc_graphify.elf) ==="
GR_ELF="$ROOT/out/hsc_graphify.elf"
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
echo "[OK] Target 10 out/hsc_graphify.elf compiled in ${GR_CMP_MS}ms ($GR_CMSG), mini-graph in ${GR_RUN_MS}ms: $GR_OUT (jq valid, 0 self-loops)"

echo "=== [14/14] Planted-Fault Refusal (6 Compile-Time Negative Tests) ==="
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
  [[ "$emsg" == "COMPILE_ERR $code" ]] || die "fault $name expected 'COMPILE_ERR $code', got '$emsg'"
  echo "  [fault refused ok] $name -> rc=$rc stderr='$emsg' no_elf=1"
}
check_fault "unannotated_until" 2 "ask until(step(0), done)"
check_fault "undef_fn"          6 "ask ghost_fn(5)"
check_fault "arity_mismatch"    7 "sq(x) = x * x; ask sq(1, 2)"
check_fault "undef_var"         8 "ask no_such_var + 1"
check_fault "dup_fn"            3 "f(x) = x; f(x) = x + 1; ask f(1)"
check_fault "syntax_err"        1 "ask 1 + * 2"

echo "================================================================="
echo "ALL_BOOTSTRAP_V090_CHECKS_PASSED: S2==S3=$SHA2 (${SZ2}B) S1->S2=${S1_TO_2_MS}ms S2->S3=${S2_TO_3_MS}ms ts=${TS_CMP_MS}ms sandhi=${SANDHI_CMP_MS}ms meter=${METER_CMP_MS}ms rupa=${RUPA_CMP_MS}ms L4=${L4_CMP_MS}ms/${L4_RUN_MS}ms L10=${L10A_CMP_MS}ms/${L10B_CMP_MS}ms L11=${L11_CMP_MS}ms/${L11_RUN_MS}ms L12=${L12_CMP_MS}ms/${L12_RUN_MS}ms hj12=${HJ_MS}ms wit=${WIT_CMP_MS}ms graphify=${GR_CMP_MS}ms/${GR_RUN_MS}ms faults=6/6"
echo "================================================================="
