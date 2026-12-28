# Prediction Sheet 28 — HoneySpeakC v1.0.0 Arbitrary-Precision Exact BigInt (`Tag-3 kind=4`), 2-Arg NUL-Safe `bytes(val, n)`, 3-Stage `S2 == S3` Fixed Point & Unified Bare-Metal Silicon Compiler (`out/hsc_silicon.elf`)

- **Date (UTC):** 2026-12-28
- **Target Files:**
  - `src/hsc_ast_parser.hny` (`C14 v1.0.0`, adds `HSA_V10_VERSION = "v1.0.0"`, preserving `v0.5.0..v0.9.0`)
  - `src/hsc_native_x86.hny` (`C15 v1.0.0`, 65-routine `HNY64` runtime: `Tag-3 kind=4` arbitrary-precision exact BigInt `[4, sign, nlimbs, limbs...]` with canonical auto-demotion to Tag-0 in `[-2^61, 2^61-1]`, seamless overflow promotion in `+`/`-`/`*`/`-x`/`^`/`div`/`mod`/`read/2`/`gcd`/`lcm`/`abs`/`min`/`max`, BigInt equality/comparison/printing/`text(big, 10|16)`/`length(big)`/`O(k/8)` `256^k` + 1-limb & power-of-2 `divmod`, 2-arg NUL-safe `bytes(val, n)`, BigInt integer literals `> 2^61-1`, `HSB_V10_VERSION = "v1.0.0"`, `HSB_LB_RT10_MAX = 65`, `length(HSB_R10_OFFS) == 66`, preserving `HSB_R6/R7/R8/R9_OFFS`)
  - `progs/hsc_compiler.hny` (`v1.0.0` 65-routine self-hosting native compiler in 1-to-1 parity with `C14+C15 v1.0.0` -> `out/hsc_compile.elf`)
  - `progs/hsc_silicon_cli.hny` (thin pure-HoneySpeak CLI driver over unmodified `C1..C12` + `hsb_dispatch_v6`, compiled via `out/hsc_treeshake.elf` + `out/hsc_compile.elf` -> `out/hsc_silicon.elf`)
  - `tests/t24_v100_bigint_silicon.hny` (`t24_` prefix, `0` `until()`, Law-L1 `--orders 12 --assert-pass` standalone + `--libs 15`)
  - `tests/verify_bootstrap.sh` (updated for `v1.0.0`: `S0 (/tmp/hsc_v090_seed.elf) -> S1 -> S2 == S3`, BigInt live parity vs `~/bin/hny`, `bytes(val, n)`, and `out/hsc_silicon.elf` 100% SHA-256 identity vs `honeyspeakc.sh` / `~/bin/hny` across all SPIR-V 1.3 shaders, all bare-metal silicon ELFs, Verilog RTL, Jump `.hny`, and 17/17 Sanskrit dispatch)
- **Hard Constraint:** 100% Pure HoneySpeak / Honey V1 (`0` Rust, `0` C/C++, `0` LLVM/GCC/Assembler/Linker, `0` Python, `0` JavaScript). Every unavoidable `until()` annotated (`-- choice <sym>:`), `audit_stepping.sh --strict --c7-check` = `CLEAN`, Law L1 `--orders 12 --assert-pass` (`0 walls`, `0 choices`), `0` symbol collisions across all 15 HSC / 91 native / 149 ecosystem libs.

## Falsifiable Pre-Run Predictions

### Deliverable 1 — HoneySpeakC v1.0.0 65-Routine `HNY64` BigInt & `bytes(val, n)` Runtime Parity (`C14+C15` & `progs/hsc_compiler.hny`)
1. **Version & Backward Compatibility:**
   - `HSA_VERSION == "v0.5.0"`, `HSA_V6_VERSION == "v0.6.0"`, `HSA_V7_VERSION == "v0.7.0"`, `HSA_V8_VERSION == "v0.8.0"`, `HSA_V9_VERSION == "v0.9.0"`, `HSA_V10_VERSION == "v1.0.0"`.
   - `HSB_VERSION == "v0.5.0"`, `HSB_V6_VERSION == "v0.6.0"`, `HSB_V7_VERSION == "v0.7.0"`, `HSB_V8_VERSION == "v0.8.0"`, `HSB_V9_VERSION == "v0.9.0"`, `HSB_V10_VERSION == "v1.0.0"`.
   - `HSB_LB_RT_MAX == 27` (`length(HSB_R6_OFFS) == 28`), `HSB_LB_RT7_MAX == 44` (`length(HSB_R7_OFFS) == 45`), `HSB_LB_RT8_MAX == 46` (`length(HSB_R8_OFFS) == 47`), `HSB_LB_RT9_MAX == 49` (`length(HSB_R9_OFFS) == 50`), `HSB_LB_RT10_MAX == 65` (`length(HSB_R10_OFFS) == 66`).
   - `src/hsc_ast_parser.hny`, `src/hsc_native_x86.hny`, and ALL test suites `t18..t24` pass `./hsc_gate.sh` (`ADMITTED`, `--orders 12 --assert-pass`, `0 walls`, `0 choices`) both standalone and `--libs 15`.
   - `0` symbol collisions internally across 15 HSC libs and externally across all HoneySpeak + HoneySwarm ecosystem libs.
2. **Exact Arbitrary-Precision BigInt (`Tag-3 kind=4`) Semantics (100% Parity between `out/hsc_compile.elf`, `HSC_COMPILE_ENGINE=hny`, and `~/bin/hny`):**
   - **Boundary promotion & canonical auto-demotion around $\pm 2^{61}$:**
     - `2305843009213693951 + 1 == 2305843009213693952` (promotes to BigInt), `(2305843009213693951 + 1) - 1 == 2305843009213693951` (auto-demotes to Tag-0).
     - `-(0 - 2305843009213693952) == 2305843009213693952` (unary `-` overflow promotes to BigInt `+2^61`), `-(2305843009213693951 + 1) == 0 - 2305843009213693952` (auto-demotes to Tag-0 `-2^61`).
     - `10^30 - 10^30 == 0` and `zero(10^30) == 0` and `zero(10^30 - 10^30) == 1`.
   - **Exact Powers, Products, Euclidean `div`/`mod`, `gcd`/`lcm`, Comparisons, `abs`/`min`/`max`, `length`, `text`, `read/2`:**
     - `10^30 == 1000000000000000000000000000000`, `text(10^30, 10) == "1000000000000000000000000000000"`, `text(0 - 10^30, 10) == "-1000000000000000000000000000000"`.
     - `256^1608` computes cleanly, `length(256^1608) == 1609`, `length(256^1608 - 1) == 1608`, `((256^1608) div (256^1600)) == 256^8 == 18446744073709551616`.
     - Garner CRT reach `65537 * 786433 * 998244353 == 51449972667863334913` matches exact literal `51449972667863334913`.
     - Negative Euclidean BigInt division: `(-100000000000000000000) div 3 == -33333333333333333334`, `(-100000000000000000000) mod 3 == 2`, `(-100000000000000000000) div 10000000000000000000 == -10`, `(-100000000000000000000) mod 10000000000000000000 == 0`, `(-100000000000000000001) div 10000000000000000000 == -11`, `(-100000000000000000001) mod 10000000000000000000 == 9999999999999999999`.
     - `gcd(10^30, 10^25) == 10^25`, `lcm(10^15, 10^15 + 1) == 1000000000000001000000000000000`.
     - `text(256^10 + 17, 16) == "100000000000000000011"`, `text(0 - (256^10 + 17), 16) == "-100000000000000000011"`.
     - `read("1000000000000000000000000000000", 10) == 10^30`, `read("-1000000000000000000000000000000", 10) == (0 - 10^30)`, `read("100000000000000000011", 16) == (256^10 + 17)`.
     - `abs(0 - 10^30) == 10^30`, `min(10^30, 0 - 10^30) == (0 - 10^30)`, `max(10^30, 5) == 10^30`, `(0 - 10^30) < 0`, `0 < 10^30`, `10^30 > 10^29`, `(0 - 10^30) < (0 - 10^29)`.
   - **2-Arg NUL-Safe `bytes(val, n)`:**
     - `bytes(65 * 65536 + 0 * 256 + 66, 3)` outputs exact 3 raw bytes `41 00 42` (preserving embedded `0x00`, NO trailing newline under `ask bytes(val, n)`).
     - `bytes(0, 4)` outputs `00 00 00 00`; `bytes(256 + 65, 1)` outputs `41`; `bytes(1, 0)` outputs 0 bytes; `bytes(256^10 + 65, 11)` outputs `01 00 00 00 00 00 00 00 00 00 41`.
   - **Runtime Walls (Exit Code `3`):**
     - `length(0 - 10^30)`, `bytes(0 - 1, 4)`, `bytes(0 - 10^30, 4)`, `bytes(1, 0 - 1)`, `bytes("abc", 3)`, `10^30 div 0`, `10^30 div (0 - 3)`, `10^30 mod 0`, `10^30 mod (0 - 3)`, `2 ^ (0 - 1)` all exit cleanly with Honey wall code `3`.
   - **Compile-Time Planted Faults:**
     - `bytes()` (0 args) and `bytes(1, 2, 3)` (3 args) refused with `HSB_ERR_UNDEF_FN` / `COMPILE_ERR 6`; corrupted ELF rejected by `hsb_verify_native_elf`.

### Deliverable 2 — True 3-Stage Self-Hosting `v1.0.0` Fixed-Point Bootstrap (`S2 == S3`)
3. **Bootstrap Fixed Point:**
   - `audit_stepping.sh --strict --c7-check src/ progs/hsc_compiler.hny progs/hsc_silicon_cli.hny` -> `unlabelled_until=0 c7_verified=1 status=CLEAN`.
   - `S0 (/tmp/hsc_v090_seed.elf) -> S1 -> S2 -> S3` succeeds cleanly; `SHA-256(out/hsc_compile_s2.elf) == SHA-256(out/hsc_compile_s3.elf)` (100% bit-exact fixed point, installed to `out/hsc_compile.elf`, valid `ELF64 X86-64` at `0x400078`).

### Deliverable 3 — Unified Standalone Bare-Metal Silicon/GPU/Verilog/Dispatch Compiler (`out/hsc_silicon.elf`)
4. **Unmodified `C1..C12` + `hsb_dispatch_v6` Native Compilation (`progs/hsc_silicon_cli.hny` -> `out/hsc_silicon.elf`):**
   - Tree-shaken via `out/hsc_treeshake.elf` and compiled cleanly via `v1.0.0` `out/hsc_compile.elf` (`allow_until=1`) directly from unmodified `src/hsc_{ir,treeshake,jump_lower,spirv,silicon,netlist,parser,crt_clocks,geometry,epistemic_abi,model_physics,scout_silicon}.hny` + `hsb_dispatch_v6`.
   - **100% SHA-256 BYTE-FOR-BYTE IDENTITY** between `out/hsc_silicon.elf` and `honeyspeakc.sh` (`~/bin/hny`) across ALL targets:
     - **6/6 SPIR-V 1.3 GPU Compute Shaders:** `1d` (844 B), `crt` (964 B), `hex` (1,608 B), `cpe` (844 B), `scout` (960 B), `ico` (1,332 B).
     - **14/14 Bare-Metal Silicon ELFs:** `elf-x86` (297 B), `elf-avx2` (303 B), `elf-riscv` (160 B), `crt-x86` (391 B), `pca31` (346 B), `wheel` M5/M6/M7 (394 B), `judge-elf` (299 B), `model-cpe-avx2` (259 B), `model-ew-x86` (243 B), `scout-fermat` (301 B), `scout-wheel` (341 B), `scout-holo` (264 B), `scout-snf` (321 B), `scout-ico-x86` (317 B) — and emitted x86-64/AVX2 ELFs execute directly on bare-metal Linux with exact expected exit codes / outputs!
     - **Verilog-2001 RTL & Gate Summary:** 1D systolic Verilog (`netlist 0`), gate summary JSON (`netlist 1`), and 2D hexagonal Verilog (`hex-verilog`).
     - **Jump `.hny` Emitters:** `jump` (kinds 1–4), `crt-hny`, `hex-hny`, `steel-bar`, `model-hny` (modes 1–3).
     - **RTL Equivalence Prover:** `rtl-equiv` returns `1` for valid stencil `(997, 3, 5, 2, 11)` matching `hse_prove_rtl_equiv_8` via native `holding_jump`!
     - **17/17 Bilingual Sanskrit Dispatch:** `dispatch` outputs byte-identical `HONEYSPEAKC_V6` lines for all 17 Devanagari == IAST terms matching `honeyspeakc.sh dispatch`!
   - Executes in milliseconds (dramatic speedup over `~/bin/hny`).
