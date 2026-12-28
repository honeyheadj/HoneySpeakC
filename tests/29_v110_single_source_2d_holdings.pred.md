# Prediction Sheet 29 — HoneySpeakC v1.1.0 True Single-Source Self-Hosting (`C1+C5+C14+C15` Directly, Retiring `progs/hsc_compiler.hny`) + Full Multi-Dimensional Placed Holdings (`square(2)`, `hexagonal(2)`, `along`, `here`, `zero`, `lift`, `file`, `[a..b]`, `HE-NLM-02`, Tuples & 2D $O(N^3 \log T)$ Linear Matrix Jumps)

- **Date (UTC):** 2026-12-28
- **Target Files:**
  - `src/hsc_ast_parser.hny` (`C14 v1.1.0`, adds `HSA_V11_VERSION = "v1.1.0"`, preserving `v0.5.0..v1.0.0`; lexes `..` `HSA_TK_DOTDOT = 30`; parses `[a..b]` -> `HSA_ND_RANGE = 11`; 16-bucket pure-functional `hsa_has_fn` duplicate-fn table)
  - `src/hsc_native_x86.hny` (`C15 v1.1.0`, 77-routine `HNY64` runtime: `HSB_V11_VERSION = "v1.1.0"`, `HSB_LB_RT11_MAX = 77`, `length(HSB_R11_OFFS) == 78`, preserving `HSB_R6/R7/R8/R9/R10_OFFS`; 16-bucket pure-functional `ftab`; `HE-NLM-02` Tag-2 Text -> BigInt promotion; $O(N)$ power-of-2 shift fast path in `BIG_MUL`; `Tag-3 kind=5` Honey V1 Tuple for `until(...)` & multi-holding `rule after T` + Honey V1 `at` pair-list integer fallback; `Tag-3 kind=6` Placed 2D Holding, `kind=7` Shifted Cell View, `kind=8` Staged Scalar, `kind=9` Block Descriptor (`square(2)`/`hexagonal(2)`); `[a..b]` range, 3-arg `holding(B, [w, h], init)`, `file(path, [w, h], offset)`, `along(u, d)` with arbitrary nesting, `here`, `zero(x)` on Int/BigInt/Staged/Cell, `read(x, p, k)` on scalar & 1D/2D holdings, Frobenius/Teichmüller `lift(x)` & `lift(x, steps)`, `total(h)`, toroidal `h at [x, y]`, and `(rule(args...) after T)` with compile-time sound linearity detector + exact $O(N^3 \log T)$ affine matrix jump for 1D/2D `square(2)` & `hexagonal(2)` linear rules up to $T = 10^{12}$+)
  - `progs/hsc_compile_cli.hny` (thin ~25-line single-source CLI driver over unmodified `C1 + C5 + C14 + C15` -> `out/hsc_compile.elf`)
  - `_to_delete/progs/hsc_compiler_v100.hny` (archived copy of retired `progs/hsc_compiler.hny` — zero file deletions!)
  - `tests/t25_v110_single_source_2d_holdings.hny` (`t25_` prefix, `0` `until()`, Law-L1 `--orders 12 --assert-pass` standalone + `--libs 15`)
  - `tests/verify_bootstrap.sh`, `honeyspeakc.sh`, `verify_all.sh`, `mcp_server.sh`, `VERSION` (`1.1.0`), `README.md`, `ARCHITECTURE.md`, `COMPILER_SPEC.md`, `skills/honeyspeakc/SKILL.md`
- **Hard Constraint:** 100% Pure HoneySpeak / Honey V1 (`0` Rust, `0` C/C++, `0` LLVM/GCC/Assembler/Linker, `0` Python, `0` JavaScript). Every unavoidable `until()` annotated (`-- choice <sym>:`), `audit_stepping.sh --strict --c7-check` = `CLEAN`, Law L1 `--orders 12 --assert-pass` (`0 walls`, `0 choices`), `0` symbol collisions across all 15 HSC / 91 native / 149 ecosystem libs.

## Falsifiable Pre-Run Predictions

### Deliverable 1 — True Single-Source Self-Hosting (`C1 + C5 + C14 + C15` Directly -> `out/hsc_compile.elf`)
1. **Zero Duplicate Compiler Code:**
   - `progs/hsc_compiler.hny` is retired to `_to_delete/progs/hsc_compiler_v100.hny` (not deleted).
   - `honeyspeakc.sh build-compiler --verify` builds `out/hsc_compile.elf` directly from unmodified `src/hsc_ir.hny` + `src/hsc_silicon.hny` + `src/hsc_ast_parser.hny` + `src/hsc_native_x86.hny` + `progs/hsc_compile_cli.hny` (tree-shaken via `out/hsc_treeshake.elf`).
   - True 3-stage single-source fixed point: `S0 (existing out/hsc_compile.elf) -> S1 -> S2 -> S3`, with **`SHA-256(out/hsc_compile_s2.elf) == SHA-256(out/hsc_compile_s3.elf)`** bit-for-bit identical, valid `ELF64 X86-64` at `0x400078`, zero `~/bin/hny` compilation fallback.
   - `out/hsc_compile.elf` compiles unmodified `C1..C12` (`out/hsc_silicon.elf`), `C13` (`out/hsc_witness.elf`), `graphify.hny` (`out/hsc_graphify.elf`), `treeshaker.hny` (`out/hsc_treeshake.elf`), `audit_stepping.hny` (`out/hsc_audit_stepping.elf`), and all 10 HoneySpeak `v1.9.0` CLI ELFs (`build-native --verify`) with 100% bit-exact parity!
2. **`HE-NLM-02` Tag-2 Text-as-Number, $O(N)$ Pow-2 `BIG_MUL`, and `Tag-3 kind=5` Tuple Parity:**
   - `"A" + 1 == 66`, `"AB" + 0 == 16706`, `"HoneySpeak" mod 1000000007 == 815369085` (exact match to `~/bin/hny`), `hsi_cat([txt, length(txt)], b)` works directly on Tag-2 texts in `C15`!
   - `256^200000 * 3` executes in `< 10 ms` via $O(N)$ power-of-2 shift fast path in `BIG_MUL`.
   - `f(r) = r at 1` on `until(...)` returning `[[0, 0], [1, 99]]` returns `[1, 99]` (Tuple positional), while `f([[0, 0], [1, 99]])` returns `99` (List assoc-map), and `[[10, 100], [20, 200]] at 1` returns `[20, 200]` (integer fallback) while `[[10, 100], [20, 200]] at 99` walls with exit code `3` — 100% identical to `~/bin/hny`!

### Deliverable 2 — Multi-Dimensional Placed Holdings, `along`, `here`, `zero`, `lift`, `file`, `[a..b]` & 2D Linear Jumps
3. **Version & Backward Compatibility:**
   - `HSA_V11_VERSION == "v1.1.0"`, `HSB_V11_VERSION == "v1.1.0"`, `HSB_LB_RT11_MAX == 77`, `length(HSB_R11_OFFS) == 78`, preserving `HSB_R6/R7/R8/R9/R10_OFFS` and `t01..t24`.
   - `src/hsc_ast_parser.hny`, `src/hsc_native_x86.hny`, and `t18..t25` all `ADMITTED` at `--orders 12 --assert-pass` (`0 walls`, `0 choices`), `0` collisions across 15 HSC / 91 native / 149 ecosystem libs.
4. **Exact Bit-for-Bit Parity with `~/bin/hny --values` across ALL Placed-Holding Constructs:**
   - **Ranges:** `[0..0] == [0]`, `[0..5] == [0, 1, 2, 3, 4, 5]`, `length([0..342]) == 343`.
   - **`square(2)` 2D Holding & Toroidal `along(u, 0..3)` + Nested `along` + Toroidal `at [x, y]`:**
     - `h1 = holding(square(2), [4, 3], [0..11])`: `[h1 at [0, 0], h1 at [1, 0], h1 at [0, 1], h1 at [3, 2]] == [0, 1, 4, 11]`.
     - `along(u, 0..3)` at `(0, 0)` == `[1, 4, 3, 8]`; at `(1, 1)` == `[6, 9, 4, 1]`.
     - Nested `along(along(u, 0), 1)` at `(1, 1)` == `10` (cell `(2, 2)`).
     - Toroidal indexing on `[3, 2]`: `at [4, 0] == 1`, `at [0 - 1, 0] == 2`.
     - Scalar fill `holding(square(2), [3, 2], 7)`: `[at [0, 0], at [2, 1], total] == [7, 7, 42]`.
   - **`hexagonal(2)` 2D Holding & Odd-R Offset `along(u, 0..5)`:**
     - `hh = holding(hexagonal(2), [4, 4], [0..15])`:
       - `(1, 1)` (odd row) -> `[6, 10, 9, 4, 1, 2]`
       - `(1, 2)` (even row) -> `[10, 13, 12, 8, 4, 5]`
       - `(0, 0)` (wrap even) -> `[1, 4, 7, 3, 15, 12]`
       - `(3, 3)` (wrap odd) -> `[12, 0, 3, 14, 11, 8]`
   - **`here` Coordinate Access:**
     - `[(hr0(h1) after 1) at [2, 1], (hr1(h1) after 1) at [2, 1]] == [2, 1]`.
   - **Staged Scalars, `read(x, p, k)` & Frobenius/Teichmüller `lift`:**
     - `r = read(2, 7, 1)`: `[r == 2, r == 9, r + 6, r * 4, r - 5] == [1, 1, 1, 1, 4]` at stage `7^1`; `zero(r) == 0`, `zero(read(0, 7, 1)) == 1`, `r ^ 3 == 1`, `0 - r == 5` at stage `7^1`.
     - `[lift(r), lift(r, 2), lift(read(6, 7, 1), 2)] == [30 at the stage 7^2, 324 at the stage 7^3, 342 at the stage 7^3]`.
     - `r7 = read(holding(square(2), [4, 1], [0, 1, 2, 6]), 7, 1)`: `[total(r7), total(lift(r7)), total(lift(r7, 2))] == [2 at the stage 7^1, 30 at the stage 7^2, 324 at the stage 7^3]`.
   - **`file(path, [w, h], offset)` Parallel Byte Plane & `hsi_count_byte_plane`:**
     - On `"ABCDEFGH"`: `file(p, [4, 2], 0)` -> `[65, 68, 69, 72]`; `fh2 = read(file(p, [4, 1], 2), 2, 8)` -> `[67, 68, 69, 70]` at stage `2^8`, `total(lift(fh2, 8)) == 28674 at the stage 2^16`, `total(lift((bis(fh2, 67) after 1) at 0, 8)) == 1 at the stage 2^16`.
   - **Multi-Holding Equation Rules & Real HoneySpeak Layer 7 `api_ganita_proofs.hny`:**
     - `eq2(x, y) = [zero(x * x + y * y - 1), y]` on `7 × 7` mod `7`: `total(lift((eq2(xs, ys) after 1) at 0, 3)) == 8 at the stage 7^4`!
     - Unmodified `api_ganita_proofs.hny` universal proofs (`ag_sol_circle_7 == 8`, `ag_univ_even == 2`, `ag_univ_fermat7 == 7`, `ag_univ_odd_sq8 == 8`, `ag_univ_no_sum2sq_3mod4 == 16`) compile natively and match `~/bin/hny` 100%!
   - **2D Linear $O(N^3 \log T)$ Matrix Jumps at $T = 10^{12}$ (`< 5 ms`!):**
     - `square(2)` `[4, 3]` mod `997`: `lin2(u) = 3 * u + 2 * along(u, 0) + 5 * along(u, 2)` -> `after 1` == `47`, `after 5` == `91`, **`after 1000000000000` == `167 at the stage 997^1`**!
     - `hexagonal(2)` `[4, 4]` mod `997`: `hlin(u) = 3 * u + 2 * (along 0..5)` -> `after 1` == `79`, `after 4` == `357`, **`after 1000000000000` == `796 at the stage 997^1`**!
   - **Planted Faults (Runtime Walls Exit `3`):**
     - `[5..3]`, `[0..70000]`, `square(3)`, `hexagonal(2)` with odd height `[4, 3]`, `holding(square(2), [2, 2], [1, 2, 3])` (length mismatch), `file` shorter than `offset + w*h`, `along(h1, 0)` outside place rule, `here` outside place rule all exit cleanly with Honey wall code `3`!
