# Pre-Run Prediction Sheet 30: HoneySpeakC v1.2.0 — Inline x86-64 Fast Paths, Arbitrary-Precision BigInt `ratio`/`quotients`/`convergents`, Native `whole()` CRT & Zero-Libc Multi-Core `SYS_clone`+`SYS_futex` 2D Holdings

- **Date:** 2026-12-28
- **Repository:** `/home/kingchipo/AGDEV/honeyspeakc/`
- **Target Version:** `v1.2.0` (`C14 v1.2.0` + `C15 v1.2.0`, 78-routine zero-libc `HNY64` runtime)
- **Hard Laws:** 100% Pure HoneySpeak + POSIX Bash (0 Rust, 0 C, 0 C++, 0 LLVM, 0 Python, 0 JS); Law L1 `--orders 12 --assert-pass`; 0 unlabelled `until()`; true single-source `S0 -> S1 -> S2 == S3` fixed point.

## Empirical `v1.1.0` Baselines (Measured Pre-Edit on 16-Thread Linux x86-64)
- `fib(34)` (`5702887`): `84 ms`
- `240x180` 2D holding `after 1` (`60` work steps/cell, `total = 1415117641`): `35 ms`
- Single-source self-compile (`C1+C5+C14+C15+progs/hsc_compile_cli.hny`): `354 ms`, `540,552 B`
- `hx_movers_exact.hny` (`hm_turn_about` 96-bit `ratio()`): FAILS with wall exit `3` in `v1.1.0`
- `whole(...)` CRT intrinsic: UNDEFINED (`HSB_ERR_UNDEF_FN`) in `v1.1.0`

## Falsifiable Predictions (Sealed BEFORE Editing Compiler Sources)

### P1 — Metadata, 78-Routine Runtime Invariants & Zero Collisions
1. `HSA_V12_VERSION == "v1.2.0"`, `HSB_V12_VERSION == "v1.2.0"`, and all historical version constants (`v0.5.0`..`v1.1.0`) and runtime offset tables (`HSB_R6_OFFS`..`HSB_R11_OFFS`, lengths `28, 45, 47, 50, 66, 78`) remain preserved.
2. `HSB_LB_WHOLE == 78`, `HSB_LB_RT12_MAX == 78`, `length(HSB_R12_OFFS) == 79`, `hsi_len(HSB_RT_BLOCK) == HSB_R9_OFF_LCM + hsi_len(HSB_R9_LCM)`, `hsb_cache_sz(4094) == 65536`, `hsb_cache_sz(4095) == 69632`.
3. `0` symbol collisions across all 15 `honeyspeakc` libs, 46 `honeyspeak` libs, and `HoneySwarm`; `audit-stepping --strict --c7-check` reports `unlabelled_until=0 c7_verified=1 status=CLEAN`.

### P2 — Inline x86-64 Tag-0 Fast Paths & Truthy Skip
1. Inline Tag-0 fast paths for `+`, `-`, `*`, `<`, `<=`, `>`, `>=`, `==`, `!=`, unary `-` and Tag-0 fast-skip before `DEREF_CELL` on conditional/loop branches preserve 100% bit-exact parity across all Tag-0, overflow->BigInt, Rational, Staged Scalar, 1D/2D Holding, Cell View, Text, List, and Tuple operations.
2. `fib(34)` (`5702887`) runs in `<= 45 ms` (`>= 1.8x` faster than `v1.1.0`'s `84 ms`).
3. Single-source `S2 -> S3` self-compile runs faster than `v1.1.0`'s `354 ms` (`< 330 ms`).

### P3 — Arbitrary-Precision BigInt `ratio`, Canonical Normalization, `quotients`/`convergents` & Unmodified `hx_movers_exact.hny`
1. `Tag-3 kind=1` Rational stores tagged `[1, num_tag, den_tag]` in canonical reduced form (`den > 0`, `gcd(|num|, den) == 1`); any rational reducing to `den == 1` normalizes directly back to Tag-0 Int or Tag-3 `kind=4` BigInt (`ratio(6, 2) == 3`, `ratio(2^70, 1) == 2^70`, `ratio(6, 2) div 2 == 1`).
2. `ratio(2^96 + 4, 2^96 + 2)`, `ratio(2^70, 3) + ratio(2^70, 6)`, `ratio(2^70, 3) == ratio(2^71, 6)`, `ratio(2^70, 3) < ratio(2^70 + 1, 3)`, `ratio(2^70, 3) ^ 2`, `ratio(3, 2) ^ 0`, `-ratio(2^96, 3)`, `abs(ratio(0 - 2^96, 3))`, `quotients(ratio(2^96 + 3, 90))`, `convergents(ratio(2^96 + 3, 90))`, and mixed `BigInt + Ratio` / `BigInt * Ratio` / `BigInt < Ratio` match `~/bin/hny --values` 100% bit-for-bit.
3. Unmodified HoneySpeak Library #23 `hx_movers_exact.hny` (`hm_turn_about([28, -12], [0, 0], 15)`, `hm_turn_about([28, -12], [0, 0], 105)`, `hm_turn_about([100, 0], [0, 0], 36000045)`, `hm_meet_bounce_1d(2, 3, 8, -1, 0, 10)`, `hm_meet_bounce_2d(1, 2, 1, 2, 5, 4, -1, 1, 0, 0, 8, 8)`, `hm_wh3`) compiles natively via `out/hsc_compile.elf` and matches `~/bin/hny --values` 100% bit-exact.

### P4 — Native Arbitrary-Precision `whole()` CRT (`#78`)
1. `whole([])`, `whole([[3, 2], [5, 3]])`, `whole([[4, 1], [6, 3]])`, `whole([[7, -2], [11, 13]])`, `whole([[12, 5], [18, 11], [30, 29]])`, 100-bit BigInt `whole([[100000000000000000003, 7], [100000000000000000019, 13]])`, `whole(read(10, 7, 1))`, `whole(read(100, 2, 8))`, and `whole([[7, read(10, 7, 1)], [5, 2]])` match `~/bin/hny --values` bit-for-bit on `at "order"`, `at "number"`, and `at "standing"`.
2. Unmodified HoneySpeak `lt_engine_clocks.hny` (`le_true_size`, `le_reach`) and `mem_geom_ntt.hny` (`mg_join`) compile natively and match `~/bin/hny --values` 100% bit-exact.

### P5 — Zero-Libc Multi-Core `SYS_clone` + `SYS_futex` Parallel 2D `holding ... after 1`
1. Non-linear 2D `holding ... after 1` grids with `w * h >= 4096` and `h >= 8` (at top-level place context) execute row-sharded across up to 8 OS threads with per-thread private `SYS_mmap` bump heaps and `r13` metadata/memo copies, joined via `CLONE_CHILD_SETTID | CLONE_CHILD_CLEARTID` + `FUTEX_WAIT_PRIVATE`.
2. Output matches `~/bin/hny --values` 100% bit-for-bit across both Tag-0 and BigInt cell outputs, with deterministic identical output across 5 consecutive runs, and achieves `>= 3.0x` wall-clock speedup on a compute-heavy `240x180` 2D grid (`400` work steps/cell) vs single-threaded execution.
3. Multi-threaded runtime wall inside a worker thread terminates the entire process cleanly with exit code `3` via `SYS_exit_group(3)`.

### P6 — Single-Source Fixed Point, Sovereign 6-ELF Suite & Law L1 Gate
1. True single-source bootstrap (`C1+C5+C14+C15+progs/hsc_compile_cli.hny`) achieves `SHA-256(S2) == SHA-256(S3)`.
2. `./honeyspeakc.sh build-all --verify`, `./tests/verify_bootstrap.sh`, `tests/t26_v120_fast_bigint_ratio_whole_mt.hny` (`--standalone` + `--libs 15` at `--orders 12 --assert-pass`), and `./verify_all.sh 12` all pass with `0` failures.

### P7 — Planted-Fault & Runtime Wall Refusal
1. Compile-time planted faults (`ask whole()`, `ask whole(1, 2)`, corrupted ELF magic) are refused (`HSB_ERR_UNDEF_FN` / `COMPILE_ERR 6`).
2. Runtime walls (`whole([[4, 1], [6, 2]])`, `whole([[0, 0]])`, `whole([[-3, 1]])`, `whole([[3, 2], [5, 1, 0]])`, `whole(5)`, `ratio(10^30, 0)`, `ratio(1, 2) div 1`, `ratio(1, 2) mod 1`, `ratio(1, 2) ^ (0 - 1)`, and a worker-thread wall in a `240x180` parallel 2D grid) all exit cleanly with code `3`.
