# Pre-Run Prediction Sheet 31: HoneySpeakC v1.3.0 — Self-Tail-Call Optimization (TCO), Pow-2 `div`/`mod` Strength Reduction, Persistent Worker Pool + Multi-Arity Parallel 2D Holdings, Number-Theory Intrinsics (`sign`/`divisors`/`digital_root`) & Bilingual Sanskrit Conditionals + Builtin Aliases

- **Date:** 2026-12-28
- **Repository:** `/home/kingchipo/AGDEV/honeyspeakc/`
- **Target Version:** `v1.3.0` (`C14 v1.3.0` + `C15 v1.3.0`, 81-routine zero-libc `HNY64` runtime)
- **Hard Laws:** 100% Pure HoneySpeak + POSIX Bash (0 Rust, 0 C, 0 C++, 0 LLVM, 0 Python, 0 JS); Law L1 `--orders 12 --assert-pass`; 0 unlabelled `until()`; true single-source `S0 -> S1 -> S2 == S3` fixed point (verified in `/tmp/hsc_v130_out/` without touching `out/*.elf`).

## Empirical `v1.2.0` Baselines (Measured Pre-Edit on 16-Thread Linux x86-64)
- Tree-shaken single-source `S2 -> S3` self-compile (`C1+C5+C14+C15+progs/hsc_compile_cli.hny`): `255–304 ms`, `580,792 B` (`SHA-256 = 23d9e7369bada28c612b24d42a08aa2140f537f488f5ff828742bc44b74d0a00`)
- `fib(34)` (`5702887`): `45 ms`
- Tail-recursive `sum_tail(1000000, 0)`: **SEGFAULT (`rc=139`, stack overflow)** in `v1.2.0`
- Multi-tick 2D `holding(square(2), [128, 128], 1)` light kernel `after 8`: `13 ms`; `after 32`: `55–67 ms` (spawns/tears down 7 threads per tick in `v1.2.0`)
- Multi-tick 2D `holding(square(2), [128, 128], 1)` `until=30` kernel `after 8`: `30–32 ms`
- Multi-arity `arity == 2` 2D `128x128` grid `after 4` (`until=100` kernel, single-threaded in `v1.2.0`): `232–255 ms`; recursive `work=120` kernel: `193–196 ms`
- `sign`, `divisors`, `digital_root` intrinsics: **UNDEFINED (`HSB_ERR_UNDEF_FN`)** in `v1.2.0`; `lt_engine_clocks.hny` `le_day`/`le_mem_day` fail to compile in `v1.2.0`
- `यदि ... तर्हि ... अन्यथा ...` / `yadi ... tarhi ... anyathā ...` and 11 Sanskrit builtin aliases: **SYNTAX/UNDEF ERROR** in `v1.2.0`

## Verified `~/bin/hny --values` Semantics (Probed Pre-Edit)
- `sign(x)`: `[-1, 0, 1]` on Tag-0 Int, Tag-3 `kind=4` BigInt, Tag-3 `kind=1` Ratio, Tag-2 Text (`HE-NLM-02`: `sign("") == 0`, `sign("a") == 1`, `sign(text([0, 0])) == 0`, `sign(text([0, 1])) == 1`), element-wise on `kind=6` 2D placed holding; walls on List, `read(...)` Staged Scalar, and 1D engine holding.
- `divisors(n)`: sorted Tag-1 List of positive divisors for whole `1 <= n <= 10^12` (including Text-as-number `"a" -> [1, 97]` and canonicalized `ratio(6, 2) -> [1, 3]`); walls on `n <= 0`, `n > 10^12`, non-integer Ratio, List, Staged Scalar, and Holding.
- `digital_root(n, base)`: `0` when `n == 0`, else `1 + ((n - 1) mod (base - 1))` for whole `n >= 0` (Tag-0, Text, or arbitrary-precision BigInt) and whole `2 <= base <= 1000000` (including `digital_root(2^100, 10) == 7`, `digital_root(2^100, 1000000) == 799360`); walls on `n < 0`, `base < 2`, `base > 1000000`, non-integer Ratio, and Staged Scalar.
- Unmodified `lt_engine_clocks.hny`: `[le_day(193), le_day(257), le_mem_day([193, 257])] == [12, 2, 12]`.
- Exact floor `div` & Euclidean `mod` by powers of 2: `[-7 div 4, -8 div 4, -9 div 4, -1 div 2, 7 div 4, -7 mod 4, -8 mod 4, -9 mod 4, -1 mod 2, 7 mod 4] == [-2, -2, -3, -1, 1, 1, 0, 3, 1, 3]`.
- `nsa_sounds` bilingual `Deva == IAST` verification: **14/14** pairs bit-exact (`यदि/yadi`, `तर्हि/tarhi`, `अन्यथा/anyathā`, `सम्पूर्णम्/sampūrṇam`, `अनुपातः/anupātaḥ`, `कुलम्/kulam`, `धारणम्/dhāraṇam`, `अनुदिशम्/anudiśam`, `अत्र/atra`, `शून्यम्/śūnyam`, `उन्नयनम्/unnayanam`, `दैर्घ्यम्/dairghyam`, `भाजकाः/bhājakāḥ`, `चिह्नम्/cihnam`), with **0** identifier collisions across `honeyspeak`, `honeyspeakc`, and `HoneySwarm`.

## Falsifiable Predictions (Sealed BEFORE Editing Compiler Sources)

### P1 — Metadata, 81-Routine Runtime Invariants & Zero Collisions
1. `HSA_V13_VERSION == "v1.3.0"`, `HSB_V13_VERSION == "v1.3.0"`, and all historical version constants (`v0.5.0`..`v1.2.0`) and runtime offset tables (`HSB_R6_OFFS`..`HSB_R12_OFFS`, lengths `28, 45, 47, 50, 66, 78, 79`) remain preserved.
2. `HSB_LB_SIGN == 79`, `HSB_LB_DIVISORS == 80`, `HSB_LB_DIGROOT == 81`, `HSB_LB_RT13_MAX == 81`, `length(HSB_R13_OFFS) == 82`, `hsi_len(HSB_RT_BLOCK) == HSB_R9_OFF_LCM + hsi_len(HSB_R9_LCM)`, `hsb_cache_sz(0) == 65536`, `hsb_cache_sz(4094) == 65536`, `hsb_cache_sz(4095) == 69632`.
3. `0` symbol collisions across all 15 `honeyspeakc` libs, 46 `honeyspeak` libs, and `HoneySwarm`; `audit-stepping --strict --c7-check` reports `unlabelled_until=0 c7_verified=1 status=CLEAN`.

### P2 — C14 Bilingual Conditionals (`यदि ... तर्हि ... अन्यथा ...`) & 11 Sanskrit Builtin Aliases
1. `यदि <cond> तर्हि <then> अन्यथा <else>` and `yadi <cond> tarhi <then> anyathā <else>` parse identically to `[HSA_ND_SEL, cond, then_e, else_e]` with full precedence and nesting (in `<cond>`, `<then>`, `<else>`, lists, calls, and TCO functions).
2. All 11 canonical bilingual Sanskrit builtin aliases (`सम्पूर्णम्/sampūrṇam -> whole`, `अनुपातः/anupātaḥ -> ratio`, `कुलम्/kulam -> total`, `धारणम्/dhāraṇam -> holding`, `अनुदिशम्/anudiśam -> along`, `अत्र/atra -> here`, `शून्यम्/śūnyam -> zero`, `उन्नयनम्/unnayanam -> lift`, `दैर्घ्यम्/dairghyam -> length`, `भाजकाः/bhājakāḥ -> divisors`, `चिह्नम्/cihnam -> sign`) lower identically across scripts so `SHA-256(Deva ELF) == SHA-256(IAST ELF)`.
3. Malformed/unmatched conditional forms (`यदि x > 0`, `यदि x > 0 तर्हि 1`, `यदि x > 0 तर्हि 1 अन्यथा`, `यदि तर्हि 1 अन्यथा 2`, `1 तर्हि 2 अन्यथा 3`, `1 अन्यथा 2`, `यदि x > 0 अन्यथा 2`, `यदि x > 0 तर्हि 1 अन्यथा 2 अन्यथा 3`) are strictly rejected with `HSA_ERR_SYNTAX` (`COMPILE_ERR 1`).

### P3 — Self-Tail-Call Optimization (TCO) & Exact Pow-2 `div`/`mod` Strength Reduction
1. Self-recursive tail calls for `ac >= 1` user functions (including inside nested `HSA_ND_SEL` from both `[e, t] at [c]` and `यदि ... तर्हि ... अन्यथा ...`) compile to parameter-slot overwrite + `mov rsp, rbp` + `jmp rel32` with `O(1)` stack space; 0-arg memoized functions and non-tail / mutual recursion remain untouched.
2. `sum_tail(1000000, 0) == 500000500000` succeeds with exit code `0` in `< 20 ms` (vs segfault `rc=139` in `v1.2.0`), and `sum_tail` written with `यदि ... तर्हि ... अन्यथा ...` produces bit-exact output in `< 20 ms`.
3. Literal power-of-2 `div 2^k` and `mod 2^k` (`k in 1..28`) execute inline Tag-0 `sar`/`and` with fallback to `HSB_LB_DIV`/`HSB_LB_MOD` on non-Tag-0 operands (BigInt, Cell View, Text), matching `~/bin/hny --values` 100% bit-exact across positive, negative, boundary, and BigInt operands.
4. `fib(34)` (`5702887`) remains `<= 50 ms`, and tree-shaken `S2 -> S3` self-compile improves or holds fast (`<= 300 ms`).

### P4 — Persistent Worker Thread Pool (`[r13 + 24]`) & Multi-Arity (`arity > 1`) Parallel 2D Holdings
1. Persistent 7-worker `SYS_clone` + `SYS_futex` pool is lazily initialized ONCE per process in `[r13 + 24]`, reused across all ticks and across multiple `rule(...) after T` calls, and cleanly terminated via `SYS_exit_group(0)`.
2. Multi-tick `128x128` light `after 32` achieves `>= 2.0x` speedup vs `v1.2.0` (`55–67 ms` -> `< 25 ms`), and multi-arity `arity == 2` `128x128` `after 4` (`until=100` kernel) achieves `>= 3.0x` speedup vs `v1.2.0` (`232–255 ms` -> `< 80 ms`).
3. Both `arity == 1` and `arity == 2` (including mixed holding+scalar lanes and BigInt cell outputs) match `~/bin/hny --values` 100% bit-exact, pass `5x` deterministic repeatability, and propagate worker-thread runtime walls cleanly with exit code `3` via `SYS_exit_group(3)`.

### P5 — Number-Theory Intrinsics (`#79..#81`) & Unmodified `lt_engine_clocks.hny`
1. `sign(x)`, `divisors(n)`, and `digital_root(n, base)` match `~/bin/hny --values` 100% bit-exact across all Tag-0, BigInt, Ratio, Text, 2D Holding, and edge cases (`divisors(1)`, `divisors(12)`, `divisors(36)`, `divisors(97)`, `divisors(65536)`, `digital_root(0, 10)`, `digital_root(2^100, 10)`, `digital_root(2^100, 1000000)`).
2. Unmodified `honeyspeak/src/unified/lt_engine_clocks.hny` (`[le_day(193), le_day(257), le_mem_day([193, 257])] == [12, 2, 12]`) compiles natively and matches `~/bin/hny --values` 100% bit-exact.

### P6 — Single-Source Fixed Point (`S2 == S3`), Law L1 Gate & Planted Faults
1. Single-source bootstrap (`S0 (existing out/hsc_compile.elf) -> S1 -> S2 == S3`) achieves `SHA-256(S2) == SHA-256(S3)` inside `/tmp/hsc_v130_out/` without touching `out/*.elf`.
2. `tests/t27_v130_tco_pool_nt_bilingual.hny` passes `--standalone` and `--libs 15` at `--orders 12 --assert-pass`.
3. All planted compile-time faults (bad arities for `sign`/`divisors`/`digital_root`, malformed `यदि`/`तर्हि`/`अन्यथा`, corrupted ELF) and runtime walls (`sign([1])`, `sign(read(10, 7, 1))`, `divisors(0)`, `divisors(-12)`, `divisors(ratio(1, 2))`, `divisors(1000000000001)`, `digital_root(-1, 10)`, `digital_root(0 - 2^100, 10)`, `digital_root(5, 1)`, `digital_root(5, 0)`, `digital_root(5, -2)`, `digital_root(5, 1000001)`, `digital_root(ratio(1, 2), 10)`, and multi-arity worker-thread wall) exit cleanly with code `3`.
