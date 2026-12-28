# Prediction Sheet 23 — True 3-Stage Self-Hosting Native Bootstrap Compiler (`progs/hsc_compiler.hny` -> `out/hsc_compile.elf`)

- **Date (UTC):** 2026-12-28
- **Target Files:**
  - `progs/hsc_compiler.hny` (100% pure HoneySpeak standalone self-hosting native x86-64 ELF-64 compiler)
  - `tests/verify_bootstrap.sh` (end-to-end 3-stage bootstrap & production-target falsifiable verifier)
  - Output binaries (gitignored): `out/hsc_compile_s1.elf`, `out/hsc_compile_s2.elf`, `out/hsc_compile_s3.elf`, `out/hsc_compile.elf`
- **Hard Constraint:** Zero Rust, zero C, zero C++, zero LLVM/GCC/assembler/linker, zero Python, zero JavaScript. Every `until()` loop in `progs/hsc_compiler.hny` is explicitly annotated (`-- choice <sym>: <why>`).

## Falsifiable Pre-Run Predictions

1. **Zero-Slow-Stepping Audit (`audit_stepping.sh`):**
   - `audit_stepping.sh --strict --c7-check progs/hsc_compiler.hny` returns `unlabelled_until=0 c7_verified=1 status=CLEAN` (exit `0`).

2. **True 3-Stage Self-Hosting Fixed Point (`Stage 0 -> Stage 1 -> Stage 2 == Stage 3`):**
   - **Stage 0 -> Stage 1:** Frozen `v0.6.0` host compiler (`/tmp/hsc_v060_stage0_snap/honeyspeakc.sh compile progs/hsc_compiler.hny -o out/hsc_compile_s1.elf`) succeeds and produces a valid standalone Linux x86-64 ELF-64 binary (`out/hsc_compile_s1.elf`, `< 384 KiB`).
   - **Stage 1 -> Stage 2:** `out/hsc_compile_s1.elf progs/hsc_compiler.hny out/hsc_compile_s2.elf 0` compiles `progs/hsc_compiler.hny` natively on bare-metal CPU (zero `~/bin/hny` invocation!) in `< 500 ms`, printing `COMPILE_OK <bytes>` and exiting `0`.
   - **Stage 2 -> Stage 3:** `out/hsc_compile_s2.elf progs/hsc_compiler.hny out/hsc_compile_s3.elf 0` compiles `progs/hsc_compiler.hny` natively in `< 500 ms`, printing `COMPILE_OK <bytes>` and exiting `0`.
   - **Bootstrap Fixed Point:** `SHA-256(out/hsc_compile_s2.elf) == SHA-256(out/hsc_compile_s3.elf)` (100% bit-for-bit identical native compiler ELF!).
   - `out/hsc_compile.elf` is copied from `out/hsc_compile_s2.elf` and verified via `readelf -h -l` as valid `ELF64` `X86-64` `ET_EXEC` with `PT_LOAD` at `0x400000` and `e_entry = 0x400078`.

3. **Production Target Verification (Compiled Natively by `out/hsc_compile.elf` in Milliseconds):**
   - **Target 1 (`progs/treeshaker.hny`):** Compiled natively by `out/hsc_compile.elf` in `< 200 ms`; resulting ELF tree-shakes the ~5 MiB unified ecosystem bundle (`24,683+` defs) SHA-256 byte-for-byte identically to reference POSIX AWK.
   - **Target 2 (Unmodified `core.hny` External Sandhi, `78` defs):** Compiled natively by `out/hsc_compile.elf` in `< 200 ms` (vs ~68 s under `~/bin/hny`, >300x speedup!); resulting ELF passes all 5 sandhi families (`इति+अपि`, `महा+ईशः`, `रामः+गच्छति`, `तत्+च`, `सदा+एव`) bit-exact Deva == IAST == `~/bin/hny`, AND enforces `chk64` wall exit `3`.
   - **Target 3 (Unmodified Anustubh Meter, `58` defs, `allow_until=1`):** Compiled natively by `out/hsc_compile.elf` in `< 200 ms`; resulting ELF produces exact BG 1.1 `[16, 1, 0, GGGGLGGGLLGGLGLG]` (Deva == IAST) and broken-verse fault `[8, 0, 1, GGGGLGGG]`.
   - **Target 4 (General Phase 1–2 Programs & Bilingual Deva == IAST):**
     - `p1` (arithmetic, Euclidean `div`/`mod`, `^`, recursion `fib(28)=317811`, `fact(12)=479001600`, mutual recursion `is_even`/`is_odd`, `jump_affine(3,5,7,10^12,1000003)=767`, `pow_mod(2,100,10^9+7)=976371285`, CLI `arg`) matches expected values exactly.
     - Bilingual `कार्यम्`/`पृच्छ` vs `kāryam`/`pṛccha` produces SHA-256 identical ELFs.
     - `p2` (Lists, UTF-8 Texts, `text`, `length`, `at` byte/slice/pos/assoc-map/wall=3, structural `==`/`!=`, `-- choice` compiled `until`, `read_file`/`write_file`, `buf_new`/`buf_set`, `str_hash`, `str_slice_eq`, `str_find_byte`, `bcat_*`, `bytes()`) matches expected outputs and wall exit `3` exactly.

4. **Planted-Fault Refusal (Negative Tests):**
   - `out/hsc_compile.elf` refuses ALL 6 planted faults with non-zero exit code (`3`), printing `COMPILE_ERR <code>` and writing NO output ELF:
     1. Unannotated `until(step(0), done)` with `allow_until=0` (`err=2`)
     2. Undefined function call `ask ghost_fn(5)` (`err=6`)
     3. Arity mismatch `sq(x) = x * x; ask sq(1, 2)` (`err=7`)
     4. Undefined variable `ask no_such_var + 1` (`err=8`)
     5. Duplicate function `f(x) = x; f(x) = x + 1; ask f(1)` (`err=3`)
     6. Syntax error `ask 1 + * 2` (`err=1`)
