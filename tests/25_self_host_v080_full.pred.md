# Prediction Sheet 25 — HoneySpeakC v0.8.0 Full Tag-3 Self-Hosting Native Compiler (`progs/hsc_compiler.hny` -> `out/hsc_compile.elf`)

- **Date (UTC):** 2026-12-28
- **Target Files:**
  - `progs/hsc_compiler.hny` (100% pure HoneySpeak standalone self-hosting native x86-64 ELF-64 compiler upgraded from `v0.6.0` 27 routines to full `v0.8.0` 47-routine Tag-3 runtime + dynamic growable `SYS_mmap` heap + `r13` 0-arg pure-constant memoization table)
  - `tests/verify_bootstrap.sh` (end-to-end 3-stage fixed-point bootstrap & Layers 1–12 production-target verifier)
  - Output binaries (gitignored): `out/hsc_compile_s1.elf`, `out/hsc_compile_s2.elf`, `out/hsc_compile_s3.elf`, `out/hsc_compile.elf`
- **Hard Constraint:** Zero Rust, zero C, zero C++, zero LLVM/GCC/assembler/linker, zero Python, zero JavaScript. Every `until()` loop in `progs/hsc_compiler.hny` has `-- choice <sym>: <reason>` on the line immediately above it.

## Falsifiable Pre-Run Predictions

1. **Zero-Slow-Stepping Audit (`audit_stepping.sh`):**
   - `audit_stepping.sh --strict --c7-check progs/hsc_compiler.hny` outputs `unlabelled_until=0 c7_verified=1 status=CLEAN` (exit `0`).

2. **True 3-Stage Self-Hosting Fixed Point (`S0 -> S1 -> S2 == S3`):**
   - **Stage 0 -> Stage 1:** Fast frozen seed compiler (`/tmp/hsc_v070_seed.elf` or `HSC_COMPILE_ENGINE=hny honeyspeakc.sh compile` fallback) compiles `progs/hsc_compiler.hny` -> `out/hsc_compile_s1.elf` cleanly (exit `0`, `COMPILE_OK <bytes>`).
   - **Stage 1 -> Stage 2:** `out/hsc_compile_s1.elf progs/hsc_compiler.hny out/hsc_compile_s2.elf 0` compiles `progs/hsc_compiler.hny` natively on bare-metal x86-64 in `< 500 ms`, printing `COMPILE_OK <bytes>` and exiting `0`.
   - **Stage 2 -> Stage 3:** `out/hsc_compile_s2.elf progs/hsc_compiler.hny out/hsc_compile_s3.elf 0` compiles `progs/hsc_compiler.hny` natively in `< 500 ms`, printing `COMPILE_OK <bytes>` and exiting `0`.
   - **Fixed-Point Proof:** `SHA-256(out/hsc_compile_s2.elf) == SHA-256(out/hsc_compile_s3.elf)` (100% bit-exact self-hosting convergence).
   - `out/hsc_compile.elf` is copied from `out/hsc_compile_s2.elf` and verified by `readelf -h -l` as valid `ELF64` `X86-64` `ET_EXEC` with `PT_LOAD` at `0x400000` and `e_entry = 0x400078`.

3. **Dynamic Growable `SYS_mmap` Heap & `r13` 0-Arg Constant Memoization:**
   - Every parens-free 0-arg constant (`NAME = expr`) is memoized on first evaluation in `[r13 + fi * 16]`, while `()` functions (e.g. `mk_tables()`) are NOT memoized.
   - `__hny_alloc` checks `r14 <= [r13 + 0]` on the fast path and transparently maps a fresh `max(256 MiB, size + 64 KiB)` anonymous RW slab via `SYS_mmap` whenever exceeded (preserving all caller registers).
   - A heap-stress test allocating `> 300 MiB` across slabs succeeds cleanly with zero segfault and exact checksum.

4. **Live Millisecond Native Compilation of Unmodified HoneySpeak Layers 1–12 via `out/hsc_compile.elf`:**
   - **Target 1 (`progs/treeshaker.hny`):** Compiled natively in `< 200 ms`; shakes the ~5 MiB unified ecosystem bundle SHA-256 byte-for-byte identically to reference POSIX AWK.
   - **Target 2 (Layer 1 unmodified `core.hny` external sandhi, 78 defs):** Compiled natively in `< 200 ms`; passes 5/5 sandhi families `Deva == IAST == ~/bin/hny` + `chk64` wall exit `3`.
   - **Target 3 (Layer 2 unmodified Anuṣṭubh meter, 58 defs):** Compiled natively in `< 200 ms`; BG 1.1 `[16, 1, 0, GGGGLGGGLLGGLGLG]` (`Deva == IAST`) + broken verse `[8, 0, 1, GGGGLGGG]`.
   - **Target 4 (Layer 3 unmodified `rupa_engine.hny`):** Compiled natively in `< 200 ms`; `lat`/`noun`/`form`/`passive` for `भू`/`देव`/`भू` matches `bhū`/`deva`/`bhū` identically (`[भवति, bhavati, देवः, devaḥ, भवति, bhavati, भूयते, bhūyate]`).
   - **Target 5 (Layer 4 unmodified `paricaya_any`, 743 defs across `core`+`rupa_engine`+`vcheck`+`speak`+`scene`+`tour`):** Compiled natively in `< 500 ms`; runs `"गच्छति"` and `"gacchati"` with ZERO segfault and byte-exact match against `~/AGDEV/honeyspeak/honeyspeak.sh word "गच्छति"`.
   - **Target 6 (Layer 10 unmodified `nsa_msg_digest_hex`/`nsa_msg_agree` AND `snd_pcm_dict.hny` `sd_dial_c2` + `sd_anustubh_weights`):** Both compiled natively in `< 200 ms` directly by `out/hsc_compile.elf` (zero `hny` fallback!) and match `~/bin/hny` bit-for-bit.
   - **Target 7 (Layer 11 unmodified `world_export.hny` `we_export_word` WGSL/GLSL/USDA AND Layer 12 unmodified `world_esfr.hny` `ef_emit_esfr_wgsl` 4D-ESFR WGSL):** Both compiled natively in `< 500 ms` by `out/hsc_compile.elf` and produce SHA-256 byte-exact WGSL, GLSL, USDA, and 4D-ESFR WGSL matching `~/AGDEV/honeyspeak/honeyspeak.sh export` and `esfr`.
   - **Target 8 (General Phase 1 + Phase 2 + Tag-3 `v0.8.0` Unit Suite + 6/6 Planted Faults):**
     - `p1` (recursion, `10^12` `jump_affine`, `pow_mod`, CLI `arg`, bilingual `कार्यम्`/`पृच्छ` == `kāryam`/`pṛccha` SHA-256 ELF).
     - `p2` (Lists, UTF-8 Texts, `at` slice/pos/assoc-map/wall=3, `==`/`!=`, `until`, file I/O, `buf_*`, `str_*`, `bcat_*`, `bytes`).
     - `p3` (Tag-3 `v0.8.0`): exact `ratio`/`ratio_num`/`ratio_den`, `quotients` (positive/negative/int/ratio), `convergents` (`ratio(355, 113) -> [3, 22/7, 355/113]`, `ratio(-7, 3) -> [-3, -2, -7/3]`), `read("12345", 10)` / `read("-42", 10)` / `read("ff", 16)`, `digest` SHA-256 verified against `sha256sum`, `holding`/`holding_mod`/`read(h,p,k)`/`after`/`total`/`length`, `holding_jump(..., 10^12)` in `< 5 ms`, bilingual `अनन्तरम् == anantaram` SHA-256 identical ELFs, plus wall exit `3` on `ratio(1, 0)`, oversize `holding`, and invalid `read("bad", 10)`.
     - All 6 planted compile-time faults refused with exit `3`, exact `COMPILE_ERR <code>` on stderr, and no ELF written.
