# Pre-Run Prediction Sheet — Test 13: C12 Native Bare-Metal Scout Silicon Compiler (`शिलावेगः` / `śilāvegaḥ`)

**Target Library:** `/home/kingchipo/AGDEV/honeyspeakc/src/hsc_scout_silicon.hny` (`HSK_VERSION = hsk_version = "v0.3.1"`)  
**Target Test:** `/home/kingchipo/AGDEV/honeyspeakc/tests/t13_scout_silicon.hny`  
**Sealed BEFORE Execution:** SHA-256 recorded in `tests/13_scout_silicon.pred.sha256` prior to creating and running `t13_scout_silicon.hny`.

---

## 1. Section 1 — Pure-HoneySpeak Exact Scout Oracle (`0` `until`, 32-Bit Unrolled Squaring)

- Constants & version: `HSK_VERSION == "v0.3.1"`, `hsk_version == "v0.3.1"`, `HSK_CMD_SCOUT_SILICON == 13`, `HSK_CMD_COUNT_V4 == 14`, `HSK_BATCH_MAX == 256`, `length(hsk_summary) > 100`.
- Domain normalizers:
  - `hsk_clamp_count(0) == 1`, `hsk_clamp_count(-7) == 1`, `hsk_clamp_count(16) == 16`, `hsk_clamp_count(256) == 256`, `hsk_clamp_count(999) == 256`.
  - `hsk_norm_base(0) == 5`, `hsk_norm_base(4) == 5`, `hsk_norm_base(5) == 5`, `hsk_norm_base(100) == 101`, `hsk_norm_base(101) == 101`, `hsk_norm_base(998244347) == 998244347`.
- Exact modular exponentiation `hsk_pow2_mod(e, m)` (`0` `until`, handles all `e < 2^32`):
  - `hsk_pow2_mod(0, 101) == 1`, `hsk_pow2_mod(10, 1000) == 24`, `hsk_pow2_mod(100, 101) == 1`, `hsk_pow2_mod(998244352, 998244353) == 1`, `hsk_pow2_mod(2147483646, 2147483647) == 1`.
  - Eager-safe guards: `hsk_pow2_mod(5, 0) == 0`, `hsk_pow2_mod(5, 1) == 0`, `hsk_pow2_mod(-1, 7) == 0`.
- Exact Fermat base-2 pass & batch window strings:
  - `hsk_fermat_pass(101) == 1`, `hsk_fermat_pass(105) == 0`, `hsk_fermat_pass(341) == 1` (Poulet base-2 pseudoprime `11*31`), `hsk_fermat_pass(998244353) == 1`, `hsk_fermat_pass(998244347) == 0`, `hsk_fermat_pass(2147483647) == 1`, `hsk_fermat_pass(2) == 0`, `hsk_fermat_pass(1) == 0`, `hsk_fermat_pass(100) == 0`.
  - Window `base_odd = 101, count = 16`: `hsk_fermat_str_16(101) == "PPCPPCPCCCCCCPCP"`, `hsk_fermat_count_8(101) == 5`, `hsk_fermat_count_8(117) == 2`, sum `== 7`.
  - Window `base_odd = 998244347, count = 8`: `hsk_fermat_str_8(998244347) == "CCCPCCCC"`, `hsk_fermat_count_8(998244347) == 1` (sole hit at index 3 = `998244353`).
- Exact Coprime-30 Wheel Oracle (`M_3 = 30`):
  - `hsk_wheel_ref_mask(101) == 91` (`0b01011011`: indices `0, 1, 3, 4, 6`).
  - `hsk_wheel_ref_mask(998244347) == 203` (`0b11001011`: indices `0, 1, 3, 6, 7`).
  - `hsk_wheel_ref_mask(5) == 218` (`0b11011010`: indices `1, 3, 4, 6, 7`).
  - `hsk_wheel_ref_mask(100) == 0` (even sequence, zero coprime survivors).

---

## 2. Section 2 — Bare-Metal Linux x86-64 Batch Fermat Base-2 Scout ELF-64 (`hsk_emit_fermat_batch_x86_elf`)

- Exact binary size: **`301` bytes** (`120` B ELF-64 header/phdr + `181` B machine code: `33` B prologue + `99` B outer/inner Fermat loop + `49` B `sys_write` + `mod 251` + `sys_exit`).
- `HSK_FB_ELF_LEN == 301`, `HSK_FB_CODE_LEN == 181`.
- Embedded parameters verified directly in ELF-64 payload:
  - `hsi_u64le_at(elf_low, 129) == 101` (`mov r12, 101`), `hsi_u64le_at(elf_low, 139) == 16` (`mov r13, 16`).
  - `hsi_u64le_at(elf_998m, 129) == 998244347`, `hsi_u64le_at(elf_998m, 139) == 8`.
  - Normalization parity: `hsi_bin_eq(hsk_emit_fermat_batch_x86_elf(100, 16), hsk_emit_fermat_batch_x86_elf(101, 16)) == 1`, `hsi_bin_eq(hsk_emit_fermat_batch_x86_elf(2, 500), hsk_emit_fermat_batch_x86_elf(5, 256)) == 1`, `hsi_bin_eq(hsk_emit_fermat_batch_x86_elf(101, 0), hsk_emit_fermat_batch_x86_elf(101, 1)) == 1`.
- Planted binary faults MUST fail `hsk_verify_fermat_batch_x86_elf`:
  - Corrupted ELF magic byte `0 -> 0` -> `0`.
  - Corrupted trailing `syscall` byte `300 -> 6` -> `0`.
  - Corrupted `sub rsp, 288` opcode byte `120 -> 0` -> `0`.
  - Truncated to `150` bytes -> `0`.
- Live bare-metal Linux x86-64 CPU execution:
  - `(base_odd=101, count=16)` -> exact `stdout = "PPCPPCPCCCCCCPCP\n"`, exact `exit_code = 7`.
  - `(base_odd=998244347, count=8)` -> exact `stdout = "CCCPCCCC\n"`, exact `exit_code = 1`, runtime `< 1 ms`.
  - `(base_odd=998244347, count=256)` -> exact 256-char `'P'/'C'` + `\n`, runtime `< 1 ms`.
  - Validated externally via `/usr/bin/readelf -h -l` (`X86-64`, `PT_LOAD`) and `/usr/bin/objdump -d -M intel`.

---

## 3. Section 3 — Direct 256-Bit AVX2 SIMD 8-Lane Coprime-30 Wheel Pre-Sieve ELF-64 (`hsk_emit_wheel_sieve_avx2_elf`)

- Exact binary size: **`341` bytes** (`120` B ELF-64 header/phdr + `157` B 256-bit AVX2 code + `64` B SIMD vectors: 32 B lane residues + 32 B coprime-30 spokes `[1, 7, 11, 13, 17, 19, 23, 29]`).
- `HSK_WH_ELF_LEN == 341`, `HSK_WH_CODE_LEN == 157`.
- Period-30 bit-exact binary invariance: `hsi_bin_eq(hsk_emit_wheel_sieve_avx2_elf(101), hsk_emit_wheel_sieve_avx2_elf(131)) == 1`.
- Distinct residue classes produce distinct binaries: `hsi_bin_eq(hsk_emit_wheel_sieve_avx2_elf(101), hsk_emit_wheel_sieve_avx2_elf(998244347)) == 0`.
- Planted binary faults MUST fail `hsk_verify_wheel_sieve_avx2_elf`:
  - Corrupted ELF magic byte `0 -> 0` -> `0`.
  - Corrupted `vpbroadcastd` VEX byte `128 -> 0` -> `0`.
  - Corrupted `vmovmskps` opcode byte `262 -> 0` -> `0`.
  - Corrupted trailing `syscall` byte `276 -> 6` -> `0`.
  - Truncated to `200` bytes -> `0`.
- Live bare-metal AVX2 CPU execution:
  - `base_odd = 101` -> exact exit code **`91`**.
  - `base_odd = 998244347` -> exact exit code **`203`**.
  - `base_odd = 5` -> exact exit code **`218`**.
  - `base_odd = 100` -> exact exit code **`0`**.
  - Validated externally via `/usr/bin/readelf -h -l` and `/usr/bin/objdump -D -b binary -m i386:x86-64 -M intel` confirming real `vmovdqu`, `vpbroadcastd`, `vpcmpeqd`, `vpor`, `vmovmskps`, `vzeroupper` instructions.

---

## 4. Section 4 — Direct SPIR-V 1.3 Batch Scout GPU Compute Shader (`hsk_emit_scout_spv`)

- Exact binary size: **`960` bytes** (`240` words, `57` instructions, `Bound = 43`, `LocalSize 64 1 1`).
- `hsv_verify_spv(spv) == 1`, `hsv_verify_gate_spv(spv) == 1`, `hsk_verify_scout_spv(spv, 256, 998244347) == 1`.
- Embedded IR/shader constants extracted by `hsv_spv_consts`:
  - `hsk_emit_scout_spv(256, 998244347)` -> `[256, 2, 3, 998244347, 30]`.
  - Even `base_odd` normalized odd: `hsi_bin_eq(hsk_emit_scout_spv(64, 100), hsk_emit_scout_spv(64, 101)) == 1`.
- Exact lane reference `hsk_scout_spv_ref_lane`:
  - `(64, 101, 0) == 1` (`101`), `(64, 101, 2) == 0` (`105`), `(64, 101, 64) == 1` (wraps mod 64), `(64, 998244347, 3) == 1` (`998244353`), `(64, 998244347, 4) == 0` (`998244355`).
- Recognized by `/usr/bin/file` as `SPIR-V binary, little-endian, version 0x010300, generator 0x48535943`.
- Planted faults MUST fail:
  - `w = 0` -> `HSI_EMPTY` (`len == 0`), `hsk_verify_scout_spv == 0`.
  - Mismatched `w` (`255 != 256`) or mismatched `base_odd` (`998244349 != 998244347`) -> `0`.
  - Corrupted magic byte `0 -> 0` -> `0`.

---

## 5. Section 5 — Bilingual Sanskrit Command #13 (`शिलावेगः` == `śilāvegaḥ`) & 14/14 Dispatch (`hsk_dispatch_v4`)

- Phonetic parity verified via HoneySpeak `nsa_sounds`: `nsa_sounds("शिलावेगः") == nsa_sounds("śilāvegaḥ") == 1682281695945986945120` (`decided 1`).
- `HSK_CMD_SCOUT_SILICON == 13`, `HSK_CMD_COUNT_V4 == 14`.
- `hsk_cmd_id_v4("शिलावेगः") == 13` and `hsk_cmd_id_v4("śilāvegaḥ") == 13`.
- All `14/14` Devanagari == IAST pairs (`0..13`) produce identical non-empty plans under `hsk_dispatch_v4(term, ir)`.
- Unknown term `"अज्ञातम्"` -> `hsk_cmd_id_v4 == HSI_M1` (`-1`), `hsk_dispatch_v4 == ""`.

---

## 6. Law L1 Gate, Stepping Audit, Ecosystem Collisions & Order Invariance

- `hsc_gate.sh src/hsc_scout_silicon.hny --libs 11 --pure-lib --orders 12` -> `ADMITTED` (`0` walls, `0` choices).
- `hsc_gate.sh tests/t13_scout_silicon.hny --libs 11 --extra src/hsc_scout_silicon.hny --orders 12 --assert-pass` -> `ADMITTED` (`0` walls, `0` choices, all `*_PASS == 1`).
- `./audit_stepping.sh --strict --c7-check src/hsc_scout_silicon.hny` -> `total_until=0 unlabelled_until=0 c7_verified=1 status=CLEAN`.
- `0` symbol collisions across all `128` Unified Ecosystem libs (`116` HoneySwarm + `11` HSC + `src/hsc_scout_silicon.hny`).
- `HONEY_TRACE=1` -> `Nothing stepped.`; `hny measure` -> `100 of 100 orders`.
