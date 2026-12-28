#!/usr/bin/env bash
# HoneySpeakC Self-Hosting 3-Stage Bootstrap & Production Target Verifier
# File: /home/kingchipo/AGDEV/honeyspeakc/tests/verify_bootstrap.sh
# 100% Pure Bash + POSIX awk + Pure-HoneySpeak native ELFs (0 Rust/C/C++/LLVM/Python/JS).
# Usage: ./tests/verify_bootstrap.sh [--rebuild-stage0]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
HS_ROOT="${HONEYSPEAK_ROOT:-/home/kingchipo/AGDEV/honeyspeak}"
HSW_ROOT="${HONEYSWARM_ROOT:-/home/kingchipo/AGDEV/HoneySwarm}"
SNAP_CLI="${HSC_STAGE0_CLI:-$ROOT/honeyspeakc.sh}"

REBUILD_S0=0
if [[ "${1:-}" == "--rebuild-stage0" ]]; then
  REBUILD_S0=1
fi

TMPD="$(mktemp -d "/tmp/hsc_agent1_verify_${$}_XXXXXX")"
trap 'rm -rf "${TMPD:-}"' EXIT

die() { echo "BOOTSTRAP_VERIFY_FAIL: $*" >&2; exit 1; }
now_ms() { date +%s%3N; }

S1="$ROOT/out/hsc_compile_s1.elf"
S2="$ROOT/out/hsc_compile_s2.elf"
S3="$ROOT/out/hsc_compile_s3.elf"
FINAL="$ROOT/out/hsc_compile.elf"
PROG="$ROOT/progs/hsc_compiler.hny"

echo "=== [1/8] Pre-Run Prediction Sheet & Zero-Slow-Stepping Audit ==="
(cd "$ROOT" && sha256sum -c tests/23_self_host_bootstrap.pred.sha256)
SA_OUT="$("$ROOT/audit_stepping.sh" --strict --c7-check "$PROG")"
echo "$SA_OUT"
grep -q 'unlabelled_until=0 c7_verified=1 status=CLEAN' <<< "$SA_OUT" || die "stepping audit not CLEAN"

echo "=== [2/8] Stage 0 -> Stage 1 -> Stage 2 -> Stage 3 Fixed-Point Bootstrap ==="
mkdir -p "$ROOT/out"
if (( REBUILD_S0 == 1 )) || [[ ! -x "$S1" ]]; then
  [[ -x "$SNAP_CLI" ]] || die "Stage-0 CLI not found: $SNAP_CLI"
  t0="$(now_ms)"
  HSC_COMPILE_ENGINE=hny "$SNAP_CLI" compile "$PROG" -o "$S1"
  t1="$(now_ms)"
  echo "STAGE0_TO_S1_MS=$((t1 - t0)) bytes=$(stat -c '%s' "$S1")"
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

echo "=== [3/8] Target 1: Native Compilation of progs/treeshaker.hny & 5 MiB Unified Bundle SHA-256 ==="
t0="$(now_ms)"
TS_CMSG="$("$FINAL" "$ROOT/progs/treeshaker.hny" "$TMPD/ts_nat.elf" 0)"
t1="$(now_ms)"
chmod +x "$TMPD/ts_nat.elf"
TS_CMP_MS=$((t1 - t0))
echo "TREESHAKER_COMPILE: $TS_CMSG elapsed_ms=$TS_CMP_MS"

# Reference POSIX awk tree-shaker (matches honeyspeakc.sh run_treeshake_awk)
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

echo "=== [4/8] Target 2: Unmodified core.hny External Sandhi (78 defs, 5 families + chk64 wall=3) ==="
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
  # Cross-check directly against ~/bin/hny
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

echo "=== [5/8] Target 3: Unmodified Anustubh Meter (58 defs, allow_until=1) ==="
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

echo "=== [6/8] Target 4a: Phase 1 General Program (recursion, 10^12 jump_affine, pow_mod, arg, Deva==IAST) ==="
cat > "$TMPD/p1.hny" <<'EOF'
fact(n) = [n * fact(n - 1), 1] at [n <= 1]
fib(n) = [fib(n - 1) + fib(n - 2), n] at [n <= 1]
gcd(a, b) = [gcd(b, a mod b), a] at [b == 0]
is_even(n) = [is_odd(n - 1), 1] at [n == 0]
is_odd(n) = [is_even(n - 1), 0] at [n == 0]
पृच्छ "इत्यपि"
पृच्छ fact(12)
पृच्छ fib(28)
पृच्छ gcd(1071, 462)
पृच्छ is_even(100) * 10 + is_odd(100)
पृच्छ jump_affine(3, 5, 7, 1000000000000, 1000003)
पृच्छ pow_mod(2, 100, 1000000007)
पृच्छ arg(1) + arg(2)
पृच्छ (0 - 7) div 3
पृच्छ (0 - 7) mod 3
पृच्छ 2 ^ 3 ^ 2
पृच्छ abs(-42) + min(9, 4) + max(9, 4) + zero(0) + argc()
EOF
"$FINAL" "$TMPD/p1.hny" "$TMPD/p1.elf" 0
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
echo "[OK] Target 4a p1 verified (fib(28)=317811, fact(12)=479001600, jump_affine=767, pow_mod=976371285, Deva==IAST SHA-256 identical)"

echo "=== [7/8] Target 4b: Phase 2 HNY64 Program (Lists, UTF-8 Texts, at, until, file I/O, buf, bcat, wall=3) ==="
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
"$FINAL" "$TMPD/p2.hny" "$TMPD/p2.elf" 0
chmod +x "$TMPD/p2.elf"
P2_OUT="$("$TMPD/p2.elf" "$TMPD/p2_in.txt" "$TMPD/p2_out.txt" "इति")"
P2_EXP=$(printf '[1, 2, [3, 4]]\nHello इत्यपि!\n-12345\nff\nWorld\nइ\n42\n200\n[10, 100]\n111\n5050\n12\n3\n1\nRAW:इति')
[[ "$P2_OUT" == "$P2_EXP" ]] || { echo "P2 GOT:"; printf '%s\n' "$P2_OUT"; echo "P2 EXP:"; printf '%s\n' "$P2_EXP"; die "p2 output mismatch"; }
[[ "$(cat "$TMPD/p2_out.txt")" == "Hello-World!" ]] || die "p2 file I/O mismatch"
printf 'ask [0] at 1\n' > "$TMPD/pwall.hny"
"$FINAL" "$TMPD/pwall.hny" "$TMPD/pwall.elf" 0 >/dev/null
chmod +x "$TMPD/pwall.elf"
PW_RC=0; "$TMPD/pwall.elf" >/dev/null 2>&1 || PW_RC=$?
[[ "$PW_RC" -eq 3 ]] || die "pwall expected exit 3, got $PW_RC"
echo "[OK] Target 4b p2 verified (Lists, UTF-8 Texts, at slice/pos/assoc-map/wall=3, ==/!=, until, file I/O, buf, str_hash, bcat, bytes)"

echo "=== [8/8] Planted-Fault Refusal (6 Negative Tests) ==="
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
echo "ALL_BOOTSTRAP_CHECKS_PASSED: S2==S3=$SHA2 (${SZ2}B) S1->S2=${S1_TO_2_MS}ms S2->S3=${S2_TO_3_MS}ms treeshaker=${TS_CMP_MS}ms sandhi=${SANDHI_CMP_MS}ms meter=${METER_CMP_MS}ms faults=6/6"
echo "================================================================="
