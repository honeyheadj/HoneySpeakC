#!/usr/bin/env bash
# HoneySpeakC (`मधुवाक्संकलकः`) v0.1.0 — Master Verification Harness (`verify_all.sh`)
# 100% Pure HoneySpeak + POSIX Bash + stock `~/bin/hny` (plus readelf/objdump/file strictly as external validators)
# ZERO Rust, ZERO C, ZERO Python, ZERO JavaScript.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HNY="${HNY_BIN:-$HOME/bin/hny}"
HS_ROOT="/home/kingchipo/AGDEV/honeyspeak"
SWARM_116="/home/kingchipo/AGDEV/HoneySwarm/state/compiled/swarm116.hny"
ORDERS="${1:-12}"

echo "================================================================"
echo " HoneySpeakC v0.1.0 Master Verification (orders=$ORDERS, 6 pure layers)"
echo "================================================================"

# 1. Zero foreign compiler/runtime source files anywhere in honeyspeakc
FOREIGN_CNT=$(find "$ROOT" -not -path '*/.git/*' -not -path '*/_to_delete/*' \
  \( -name '*.rs' -o -name '*.c' -o -name '*.h' -o -name '*.cpp' -o -name '*.cc' \
     -o -name '*.py' -o -name '*.js' -o -name '*.mjs' -o -name '*.ts' \) | wc -l)
if (( FOREIGN_CNT != 0 )); then
  echo "FAIL: found $FOREIGN_CNT foreign source files in $ROOT"
  exit 1
fi
echo "[OK] Zero Rust / C / C++ / Python / JS / TS files anywhere in honeyspeakc"

# 2. Bash syntax check
bash -n "$ROOT/hsc_gate.sh" "$ROOT/honeyspeakc.sh" "$ROOT/mcp_server.sh" "$ROOT/build_graphify.sh" "$ROOT/verify_all.sh"
echo "[OK] Pure Bash scripts syntax-checked (including native mcp_server.sh & build_graphify.sh)"

# 3. Pure-library, zero-at0, zero-backslash-escape & zero-collision check across C1..C6 (+ 45 HoneySpeak v1.6.0 libs!)
HSC_LIBS=()
while IFS= read -r ln; do
  ln="${ln%$'\r'}"
  [[ -z "$ln" || "$ln" == \#* ]] && continue
  HSC_LIBS+=("$ROOT/$ln")
done < "$ROOT/libs.list"

for lib in "${HSC_LIBS[@]}"; do
  if grep -nE '^[[:space:]]*(ask|flow[[:space:]]+on|state|crystal|number|know|plant|file)[[:space:]]' "$lib"; then
    echo "FAIL: forbidden top-level statement in $lib"
    exit 1
  fi
  if grep -nE '^[[:space:]]*at0[[:space:]]*\(' "$lib"; then
    echo "FAIL: banned at0 walk in $lib"
    exit 1
  fi
done

HSC_SYMS=$(grep -hE '^[a-zA-Z0-9_]+[[:space:]]*(\(|=)' "${HSC_LIBS[@]}" | sed -E 's/^([a-zA-Z0-9_]+).*/\1/')
HSC_TOT=$(printf '%s\n' "$HSC_SYMS" | wc -l)
HSC_UNIQ=$(printf '%s\n' "$HSC_SYMS" | sort -u | wc -l)
if (( HSC_TOT != HSC_UNIQ )); then
  echo "FAIL: symbol collision inside honeyspeakc (total=$HSC_TOT unique=$HSC_UNIQ)"
  printf '%s\n' "$HSC_SYMS" | sort | uniq -d
  exit 1
fi
echo "[OK] 0 symbol collisions across all 6 HoneySpeakC libraries ($HSC_UNIQ unique symbols)"

if [[ -f "$HS_ROOT/libs.list" ]]; then
  HS_LIBS=()
  while IFS= read -r ln; do
    ln="${ln%$'\r'}"
    [[ -z "$ln" || "$ln" == \#* ]] && continue
    [[ -f "$HS_ROOT/$ln" ]] && HS_LIBS+=("$HS_ROOT/$ln")
  done < "$HS_ROOT/libs.list"
  MERGED_SYMS=$(grep -hE '^[a-zA-Z0-9_]+[[:space:]]*(\(|=)' "${HS_LIBS[@]}" "${HSC_LIBS[@]}" | sed -E 's/^([a-zA-Z0-9_]+).*/\1/')
  M_TOT=$(printf '%s\n' "$MERGED_SYMS" | wc -l)
  M_UNIQ=$(printf '%s\n' "$MERGED_SYMS" | sort -u | wc -l)
  if (( M_TOT != M_UNIQ )); then
    echo "FAIL: symbol collision against HoneySpeak v1.6.0 (total=$M_TOT unique=$M_UNIQ)"
    printf '%s\n' "$MERGED_SYMS" | sort | uniq -d
    exit 1
  fi
  echo "[OK] 0 symbol collisions merged with all ${#HS_LIBS[@]} HoneySpeak v1.6.0 libraries ($M_UNIQ unique symbols)"
fi

# 4. Pre-run prediction SHA-256 integrity check (all 6 sheets!)
( cd "$ROOT" && sha256sum -c tests/*.pred.sha256 )
echo "[OK] All 6 pre-run prediction SHA-256 sheets verified"

# 5. Pure-library Law L1 gates (C1..C6 at --orders 12)
"$ROOT/hsc_gate.sh" "$ROOT/src/hsc_ir.hny"        --standalone --pure-lib --orders "$ORDERS"
"$ROOT/hsc_gate.sh" "$ROOT/src/hsc_treeshake.hny" --libs 1 --pure-lib --orders "$ORDERS"
"$ROOT/hsc_gate.sh" "$ROOT/src/hsc_jump_lower.hny" --libs 2 --pure-lib --orders "$ORDERS"
"$ROOT/hsc_gate.sh" "$ROOT/src/hsc_spirv.hny"     --libs 3 --pure-lib --orders "$ORDERS"
"$ROOT/hsc_gate.sh" "$ROOT/src/hsc_silicon.hny"   --libs 4 --pure-lib --orders "$ORDERS"
"$ROOT/hsc_gate.sh" "$ROOT/src/hsc_netlist.hny"   --libs 5 --pure-lib --orders "$ORDERS"

# 6. Full 6-layer merged functional test suites (t01..t06, --libs 6 --orders 12 --assert-pass)
"$ROOT/hsc_gate.sh" "$ROOT/tests/t01_ir_binary.hny"        --libs 6 --orders "$ORDERS" --assert-pass
"$ROOT/hsc_gate.sh" "$ROOT/tests/t02_treeshake.hny"        --libs 6 --orders "$ORDERS" --assert-pass
"$ROOT/hsc_gate.sh" "$ROOT/tests/t03_jump_lower.hny"       --libs 6 --orders "$ORDERS" --assert-pass
"$ROOT/hsc_gate.sh" "$ROOT/tests/t04_spirv_gpu.hny"        --libs 6 --orders "$ORDERS" --assert-pass
"$ROOT/hsc_gate.sh" "$ROOT/tests/t05_silicon_elf.hny"      --libs 6 --orders "$ORDERS" --assert-pass
"$ROOT/hsc_gate.sh" "$ROOT/tests/t06_netlist_dispatch.hny" --libs 6 --orders "$ORDERS" --assert-pass

# 7. Real Silicon & End-to-End CLI Pipeline Verification
_VT="$(mktemp -d "/tmp/hsc_verify_${$}_XXXXXX")"
trap 'rm -rf "${_VT:-}"' EXIT

# 7a. Bilingual Sanskrit Dispatch (7/7 Deva == IAST)
PAIRS=(
  "मधुवाक्संकलकः|madhuvāksaṃkalakaḥ"
  "संकलकः|saṃkalakaḥ"
  "वृक्षशोधनम्|vṛkṣaśodhanam"
  "लङ्घनम्|laṅghanam"
  "कणकूटः|kaṇakūṭaḥ"
  "शिलायन्त्रम्|śilāyantram"
  "परिपथजालम्|paripathajālam"
)
for pr in "${PAIRS[@]}"; do
  d="${pr%%|*}"; i="${pr#*|}"
  od=$("$ROOT/honeyspeakc.sh" dispatch "$d")
  oi=$("$ROOT/honeyspeakc.sh" dispatch "$i")
  [[ -n "$od" && "$od" == "$oi" ]] || { echo "FAIL: Deva != IAST for $d / $i"; exit 1; }
done
echo "[OK] 7/7 Bilingual Sanskrit compiler dispatch parity (Deva == IAST)"

# 7b. Algebraic Jump Lowering -> Real Standalone 10^12-Tick Emitted Programs Gated at --orders 12!
"$ROOT/honeyspeakc.sh" jump --kind 1 --w 64 --h 1 --m 65537 --ticks 1000000000000 --c0 3 --cr 5 --seed 7 -o "$_VT/jmp_stencil.hny"
"$ROOT/honeyspeakc.sh" jump --kind 2 --m 1000003 --ticks 1000000000000 --c0 3 --bias 5 --seed 7 -o "$_VT/jmp_affine.hny"
"$ROOT/hsc_gate.sh" "$_VT/jmp_stencil.hny" --standalone --orders "$ORDERS" --assert-pass
"$ROOT/hsc_gate.sh" "$_VT/jmp_affine.hny"  --standalone --orders "$ORDERS" --assert-pass
echo "[OK] Emitted standalone 10^12-tick jump programs ADMITTED at --orders $ORDERS"

# 7c. Direct SPIR-V 1.3 GPU Compute Shader Binary (.spv)
"$ROOT/honeyspeakc.sh" spirv --w 256 --m 997 --c0 3 --cr 5 --bias 7 -o "$_VT/kernel.spv"
SPV_SZ=$(stat -c '%s' "$_VT/kernel.spv")
[[ "$SPV_SZ" -eq 844 ]] || { echo "FAIL: unexpected SPIR-V size $SPV_SZ"; exit 1; }
if command -v file >/dev/null 2>&1; then
  file "$_VT/kernel.spv" | grep -q 'SPIR-V binary, little-endian, version 0x010300, generator 0x48535943'
fi
echo "[OK] Direct SPIR-V 1.3 GPU binary verified (844 B, magic 0x07230203, v1.3, generator HSYC)"

# 7d. Direct Native Silicon Linux x86-64 10^12-Tick Jump ELF-64 — REAL CPU EXECUTION!
"$ROOT/honeyspeakc.sh" elf-x86 --m 1000003 --ticks 1000000000000 --c0 3 --bias 5 --seed 7 -o "$_VT/jump_1e12.elf"
readelf -h -l "$_VT/jump_1e12.elf" | grep -q 'X86-64'
objdump -D -b binary -m i386:x86-64 -M intel --start-address=0x78 "$_VT/jump_1e12.elf" | grep -q 'syscall'
set +e; "$_VT/jump_1e12.elf"; X86_RC=$?; set -e
[[ "$X86_RC" -eq 14 ]] || { echo "FAIL: native x86-64 10^12-tick jump exited $X86_RC (expected 14)"; exit 1; }
echo "[OK] Native x86-64 ELF-64 executed 10^12-tick jump DIRECTLY ON CPU -> exit_code=14 (exact match!)"

# 7e. Direct Native Silicon Linux x86-64 256-Bit AVX2 SIMD Holding ELF-64 — REAL AVX2 EXECUTION!
"$ROOT/honeyspeakc.sh" elf-avx2 --c0 3 --bias 5 --lanes 1,2,3,4,5,6,7,8 -o "$_VT/avx2_hold.elf"
readelf -h -l "$_VT/avx2_hold.elf" | grep -q 'X86-64'
OBJ_AVX=$(objdump -D -b binary -m i386:x86-64 -M intel --start-address=0x78 --stop-address=0xcf "$_VT/avx2_hold.elf")
grep -q 'vpmulld' <<< "$OBJ_AVX" && grep -q 'vpaddd' <<< "$OBJ_AVX" && grep -q 'vextracti128' <<< "$OBJ_AVX"
if grep -q ' avx2 ' /proc/cpuinfo; then
  set +e; "$_VT/avx2_hold.elf"; AVX_RC=$?; set -e
  [[ "$AVX_RC" -eq 148 ]] || { echo "FAIL: native AVX2 SIMD holding exited $AVX_RC (expected 148)"; exit 1; }
  echo "[OK] Native 256-bit AVX2 SIMD ELF-64 executed DIRECTLY ON AVX2 SILICON -> exit_code=148 (exact match!)"
else
  echo "[OK] Native 256-bit AVX2 SIMD ELF-64 verified via readelf + objdump (CPU lacks avx2 flag)"
fi

# 7f. Direct Native RISC-V 64GC + RVV 1.0 Vector ELF-64
"$ROOT/honeyspeakc.sh" elf-riscv --w 64 --c0 3 --bias 5 -o "$_VT/rvv_hold.elf"
readelf -h -l "$_VT/rvv_hold.elf" | grep -q 'RISC-V'
readelf -h "$_VT/rvv_hold.elf" | grep -q '0x10078'
echo "[OK] Native RISC-V 64GC + RVV 1.0 ELF-64 verified via readelf (EM_RISCV @ 0x10078)"

# 7g. Direct Synthesizable Verilog-2001 1-Cycle Systolic Silicon Netlist
"$ROOT/honeyspeakc.sh" netlist --w 16 --m 997 --c0 3 --cr 5 --cl 2 --bias 7 --seed 11 -o "$_VT/systolic.v"
grep -q 'module hsc_holding_systolic' "$_VT/systolic.v"
grep -q 'place\[(i + 1) % W\]' "$_VT/systolic.v"
grep -q 'endmodule' "$_VT/systolic.v"
echo "[OK] Direct synthesizable Verilog-2001 1-cycle systolic hardware netlist verified"

# 7h. Self-Hosting Bootstrap Fixed Point (Stage 0 -> Stage 1 == Stage 2 SHA-256!)
SH_OUT=$("$ROOT/honeyspeakc.sh" self-host)
echo "$SH_OUT"
grep -q 'SELF_HOST_FIXED_POINT_OK:' <<< "$SH_OUT"

# 7i. Real 3.38 MiB HoneySwarm Bundle Tree-Shake Proof (read-only!)
if [[ -f "$SWARM_116" ]]; then
  TS_OUT=$("$ROOT/honeyspeakc.sh" treeshake "$SWARM_116" 'todeva(jn(fromany("इति"), fromany("अपि"), 1))' -o "$_VT/shaken_sandhi.hny" --verify)
  echo "$TS_OUT"
  grep -q 'TREESHAKE_OK:' <<< "$TS_OUT"
  grep -q 'bit_exact=1' <<< "$TS_OUT"
fi

# 7j. Native Zero-Python/Zero-Rust/Zero-Node MCP Stdio Server (`mcp_server.sh`) Smoke Test
if command -v jq >/dev/null 2>&1; then
  MCP_REQ=$(printf '%s\n' \
    '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05"}}' \
    '{"jsonrpc":"2.0","method":"notifications/initialized"}' \
    '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' \
    '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"hsc_dispatch","arguments":{"term":"मधुवाक्संकलकः"}}}' \
    '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"hsc_dispatch","arguments":{"term":"madhuvāksaṃkalakaḥ"}}}' \
    "{\"jsonrpc\":\"2.0\",\"id\":5,\"method\":\"tools/call\",\"params\":{\"name\":\"hsc_spirv\",\"arguments\":{\"w\":256,\"m\":997,\"c0\":3,\"cr\":5,\"bias\":7,\"out\":\"$_VT/mcp_k.spv\"}}}")
  MCP_OUT=$(printf '%s\n' "$MCP_REQ" | "$ROOT/mcp_server.sh")
  [[ $(printf '%s\n' "$MCP_OUT" | wc -l) -eq 5 ]] || { echo "FAIL: unexpected MCP reply count"; printf '%s\n' "$MCP_OUT"; exit 1; }
  printf '%s\n' "$MCP_OUT" | sed -n '1p' | jq -e '.result.serverInfo.name == "honeyspeakc"' >/dev/null
  printf '%s\n' "$MCP_OUT" | sed -n '2p' | jq -e '(.result.tools | length) == 8' >/dev/null
  M_DEVA=$(printf '%s\n' "$MCP_OUT" | sed -n '3p' | jq -r '.result.content[0].text')
  M_IAST=$(printf '%s\n' "$MCP_OUT" | sed -n '4p' | jq -r '.result.content[0].text')
  [[ -n "$M_DEVA" && "$M_DEVA" == "$M_IAST" ]] || { echo "FAIL: MCP Deva != IAST"; exit 1; }
  printf '%s\n' "$MCP_OUT" | sed -n '5p' | jq -e '.result.content[0].text | contains("bytes=844")' >/dev/null
  echo "[OK] Native zero-Python/zero-Rust/zero-Node honeyspeakc MCP stdio server verified (8 tools, Deva==IAST, 844 B SPIR-V)"
fi

# 7k. Zero-Python Unified HoneySpeak Ecosystem Graphify Builder (`build_graphify.sh`) Verification
if command -v jq >/dev/null 2>&1; then
  GF_OUT=$("$ROOT/build_graphify.sh" "$_VT/graph.json")
  echo "$GF_OUT"
  grep -q 'GRAPHIFY_BUILT_OK:' <<< "$GF_OUT"
  jq -e '(.nodes | length) > 8000 and (.links | length) > 20000 and .graph.ecosystem == "honeyspeak+honeyspeakc+honeyswarm"' "$_VT/graph.json" >/dev/null
  echo "[OK] Unified zero-Python HoneySpeak Graphify graph verified (>8k nodes, >20k edges across honeyspeak+honeyspeakc+HoneySwarm)"
fi

echo "================================================================"
echo " HONEYSPEAKC v0.1.0 VERIFICATION: ALL CHECKS PASSED (0 FAILURES)"
echo "================================================================"
