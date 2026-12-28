# Test 29 Pre-Run Prediction Sheet — HoneySpeakC Layer C17 Unified General-AST Silicon Backend (`src/hsc_unified_silicon.hny`, `एकीकृतशिला` / `ekīkṛtaśilā`)

**Sealed BEFORE creating or running `tests/t29_c17_unified_silicon.hny`.**

---

## 1. Architectural Contract (`C17`, reserved prefix `hsu_` / `HSU_`)
- 100% Pure HoneySpeak / Honey V1 (ZERO Rust, ZERO C, ZERO C++, ZERO Python, ZERO JavaScript, ZERO LLVM/Cranelift).
- Depends ONLY on unmodified Layers `C1` (`src/hsc_ir.hny`), `C4` (`src/hsc_spirv.hny`), `C5` (`src/hsc_silicon.hny`), `C6` (`src/hsc_netlist.hny`), and `C14` (`src/hsc_ast_parser.hny`).
- Reserved prefix `hsu_` / `HSU_` has `0` symbol collisions across all `15` `honeyspeakc` libraries AND all `46` `honeyspeak` libraries.
- Pure library ONLY (zero top-level `ask`, `flow on`, `state`, `crystal`, `number`, `know`, `plant`, or `file`). Every unavoidable AST/IR walk `until()` carries an explicit `-- choice <sym>: <why>` annotation (`0` unlabelled `until()` under `audit_stepping.sh --strict --c7-check`).
- Bridges general `C14` ASTs (`hsa_pg_lines`) directly into a flat SSA/DAG **Silicon Middle IR (`HSU_IR`)** with linearity classification (`CONST` / `LINEAR` / `NONLINEAR`), inline pure helper expansion, 0-arg constant resolution, `along(u, 0..5)` (`square(2)` and `hexagonal(2)`), `here` / `here at [0]` / `here at [1]`, arithmetic `+ - * div mod ^` and unary `-`, all 6 comparisons `== != < <= > >=`, `zero(x)`, `sign(x)`, and bilingual `यदि...तर्हि...अन्यथा` / `yadi...tarhi...anyathā` / `[f, t] at [c]` conditionals, emitting ALL THREE silicon targets directly via `C1` NUL-safe `[bigint_val, nbytes]` byte-stream algebra:
  1. **Direct Khronos `SPIR-V 1.3` GPU Compute Shader** (`hsu_emit_spirv`, verified by `C4` `hsv_verify_spv == 1`, plus full native ISA `hsu_emit_spirv_full` & extended 256-instruction verifier `hsu_verify_spv == 1`).
  2. **Direct Executable Bare-Metal Linux x86-64 256-bit `AVX2` 8-Lane SIMD ELF-64** (`hsu_emit_avx2_elf`, real `vmovdqu`/`vpermd`/`vpmulld`/`vpaddd`/`vpsubd`/`vpcmpgtd`/`vpcmpeqd`/`vpblendvb`/`vpsrad` instructions, printing exact `[v0, ..., v7]` to `stdout` and matching `~/bin/hny` bit-for-bit on live CPU execution).
  3. **Direct Synthesizable 1-Cycle `Verilog-2001` Systolic RTL** (`hsu_emit_verilog`: `module hsu_kernel` + `module hsu_kernel_mesh` with `clk`, `rst_n`, local `along_0_in..along_5_in` ports, `here_idx`/`here_x`/`here_y` wires, ternary `?:` for `SELECT`, zero latches).

---

## 2. Falsifiable Pre-Run Predictions (`tests/t29_c17_unified_silicon.hny`)

1. **`T29_LOWER_IR_PASS`:** `hsu_lower_ast(src)` lowers 7 distinct general-AST kernels into valid `HSU_IR` (`ok == 1`, `err == 0`) with exact linearity tags and exact 8-lane reference outputs matching `~/bin/hny` holding evaluations:
   - **K1 (2D `[4,2]` 4-neighbor linear stencil `2*u + along(u,0) + along(u,1) + along(u,2) + along(u,3)`):** `lin == HSU_LIN_LINEAR`, `eval == [54, 56, 62, 64, 62, 64, 70, 72]`.
   - **K2 (Nonlinear quadratic + 0-arg const `K=3` + inline helper `sq(x)=x*x` + `here at [0]`):** `lin == HSU_LIN_NONLINEAR`, `eval == [73, 92, 113, 136, 161, 188, 217, 224]`.
   - **K3 (Bilingual Devanagari / IAST / ASCII conditional `यदि u > 10 तर्हि u * 2 अन्यथा u + अनुदिशम्(u, 1) + 5` on `[4,2]`):** `lin == HSU_LIN_NONLINEAR`, `eval == [23, 25, 27, 29, 22, 24, 26, 28]`.
   - **K4 (Multi-tick modular linear `(3*u + 2*along(u,0) + 5) mod 997`, `after 3`):** `lin == HSU_LIN_LINEAR`, `ticks == 3`, `m == 997`, `eval == [430, 555, 680, 805, 930, 991, 828, 521]`.
   - **K5 (2D `hexagonal(2)` `[4,2]` `u + along(u,1) + along(u,4)`):** `geom == HSU_GEOM_HEX`, `lin == HSU_LIN_LINEAR`, `eval == [14, 13, 16, 19, 8, 11, 14, 13]`.
   - **K6 (Signed Euclidean div/mod `((u*3 - 10) div 2) + ((u*5 - 12) mod 7)` + odd-const `u div 3` + 2-param `f(x, y) = x * y + 5`):** K6 div/mod `eval == [-4, 3, 2, 2, 8, 8, 7, 7]`; 2-param `eval == [11, 17, 25, 35, 47, 61, 77, 23]`.
   - **K7 (All 6 comparisons `== != < <= > >=` + `sign(u)` + `zero(u)` + unary `-u`):** `eval == [-83, 1014, 112, 136, 136, 143, 140, 138]`.

2. **`T29_SPIRV_C4_PASS`:**
   - `hsu_emit_spirv(ir)` passes BOTH `C4`'s unmodified `hsv_verify_spv(spv) == 1` AND `hsu_verify_spv(spv) == 1` on K1 (2D stencil), K2 (nonlinear quadratic+inline+`here`), K3 (bilingual conditional — ALSO passes `hsv_verify_gate_spv == 1`), K4 (multi-tick modular linear), K5 (2D hex), odd-const `div 3`, and K7 (53-op comparison stress test).
   - `hsu_emit_spirv_full(ir)` (native `OpISub`/`OpSDiv`/`OpSMod`/`OpSGreaterThan`) and K6 (`div 2`) pass `hsu_verify_spv(spv) == 1`.
   - Devanagari and IAST versions of K3 produce 100% bit-exact identical SPIR-V binaries (`hsi_bin_eq == 1`).

3. **`T29_AVX2_ELF_PASS`:**
   - `hsu_emit_avx2_elf(ir)` passes `hsu_verify_avx2_elf(elf) == 1` and `hss_verify_elf64(elf, HSS_EM_X86_64) == 1` on K1..K7.
   - Devanagari and IAST versions of K3 produce 100% bit-exact identical AVX2 ELF-64 binaries (`hsi_bin_eq == 1`).
   - Exact 8-lane `hsu_eval_ir(ir)` matches direct `~/bin/hny` `holding(...) after T` evaluations lane-by-lane on K1, K2, K3, K4, K5, K6.

4. **`T29_VERILOG_RTL_PASS`:**
   - `hsu_emit_verilog(ir)` passes `hsu_verify_verilog(rtl) == 1` on K1..K7, `hsu_verify_verilog_sel(rtl) == 1` (ternary `?:`) on K3 and K7, emits hex odd-r neighbor wiring (`localparam integer YO = PY % 2;`) for K5, and produces 100% bit-exact identical RTL for Devanagari vs IAST K3.

5. **`T29_PLANTED_FAULTS_PASS`:**
   - Invalid AST inputs are cleanly refused (`hsu_ir_ok == 0`) with exact error codes: unlabelled `until()` (`HSU_ERR_STEPPING`), labelled `until()` inside kernel (`HSU_ERR_STEPPING`), syntax error (`HSU_ERR_PARSE`), duplicate function (`HSU_ERR_DUP_FN`), empty/no kernel (`HSU_ERR_NO_KERNEL`), unknown var (`HSU_ERR_UNKNOWN_VAR`), unsupported heap/IO call `read_file("x")` (`HSU_ERR_UNSUPPORTED_CALL`), bad `along(u, 9)` (`HSU_ERR_BAD_ALONG`), recursion cycle `r(x)=r(x)+1` (`HSU_ERR_RECURSION`), literal `u div 0` (`HSU_ERR_DIV_ZERO`).
   - Corrupted silicon binaries are rejected: corrupting SPIR-V magic byte or `OpFunctionEnd` yields `hsv_verify_spv == 0` and `hsu_verify_spv == 0`; corrupting AVX2 ELF magic or VEX prefix byte yields `hsu_verify_avx2_elf == 0`; empty/truncated Verilog yields `hsu_verify_verilog == 0`.

6. **External Gates & Live Bare-Metal Silicon Proof:**
   - `./audit_stepping.sh --strict --c7-check src/hsc_unified_silicon.hny progs/hsc_unified_silicon_cli.hny` -> `unlabelled_until=0 status=CLEAN`.
   - `./hsc_gate.sh tests/t29_c17_unified_silicon.hny --standalone --extra src/hsc_ir.hny --extra src/hsc_spirv.hny --extra src/hsc_silicon.hny --extra src/hsc_netlist.hny --extra src/hsc_ast_parser.hny --extra src/hsc_unified_silicon.hny --orders 12 --assert-pass` -> `ADMITTED (walls=0, choices=0, orders=12)`.
   - `0` symbol collisions of `src/hsc_unified_silicon.hny` across all 15 `honeyspeakc` libs AND all 46 `honeyspeak` libs.
   - Bare-metal `/tmp/hsc_p2_silicon_cli.elf` compiled via `out/hsc_compile.elf` emits `.spv`, `.elf`, `.v` in milliseconds; `/usr/bin/readelf -h` & `/usr/bin/objdump -d -M intel` confirm real `ymm` AVX2 instructions; live CPU execution of emitted `.elf` binaries matches `~/bin/hny` 100% bit-for-bit across all 8 lanes.
