# Pre-Run Prediction Sheet 37: HoneySpeakC Layer C18 General Compiled `--talk` Persistent Daemon Engine (`वार्ताकोशः` / `vārtākośaḥ` v1.5.0)

- **Date:** 2026-12-28
- **Repository:** `/home/kingchipo/AGDEV/honeyspeakc/`
- **Owned Files:**
  - `tests/37_c18_general_talk_server.pred.md` (+ `.sha256`, sealed BEFORE code edits)
  - `src/hsc_runtime_talk.hny` (C18 upgraded with general `--talk` engine; strict `hsr_` / `HSR_` prefix; 100% backward-compatible with `t30`, `progs/hsc_talk_demo.hny`, and `C15`!)
  - `progs/hsc_talk_compile_cli.hny` (NEW pure-HoneySpeak standalone `--talk` compiler driver over `C1 + C5 + C14 + C18 + C15`; strict `htc_` / `HTC_` prefix with 0 ecosystem collisions!)
  - `tests/t33_c18_general_talk_server.hny` (strict `t33_` / `T33_` prefix; passes Law L1 `--orders 12 --assert-pass` on BOTH minimal deps `C1+C5+C14+C18` AND `--libs 19`!)
  - `tests/37_c18_talk_integration_notes.md` (exact wiring guide for Coordinator)
- **Hard Laws:** 100% Pure HoneySpeak + POSIX Bash (0 Rust, 0 C, 0 C++, 0 LLVM, 0 Python, 0 JS); do NOT edit `src/hsc_native_x86.hny`; 0 unlabelled `until()`; 0 collisions across all 19 HoneySpeakC libs + 46 HoneySpeak libs + HoneySwarm; Law L1 `--orders 12 --assert-pass`.

## Verified Upstream Contracts (Probed Pre-Edit)
- **`C15` (`src/hsc_native_x86.hny`) runtime & ABI:**
  - 0-arg memoization slots live at `[r13 + (idx + 7) * 16]` (`idx = 0..fn_cnt-1`), inside `cache_sz = max(65536, align4k((fn_cnt + 7) * 16))`.
  - Therefore the general `--talk` server places its own 256 KiB persistent context & I/O buffers (`talk_ctx`) in a **dedicated `SYS_mmap` slab held in `r12`** (ZERO collision with `r13`'s memo table or arena heap!).
  - Calling convention: caller pushes `arg_{k-1} .. arg_0` right-to-left (`[rbp+16] = arg_0`, `[rbp+24] = arg_1`, ...), calls function, cleans `add rsp, 8 * k`. Return value is tagged `HNY64` in `rax`.
  - `HSB_RT_BLOCK` routines `#1 ALLOC`, `#12 TEXT2`, `#47 READ2`, `#61 BIG_TEXT`, `#71 DEREF_CELL`, `#82 ARENA_MARK`, `#83 ARENA_RESET`, `#84 ARENA_USED`, `#85 TALK_FRAME` preserve `r12, rbx, rbp, r13, r15` (`#84`/`#83` return Tag-0 `bytes << 2`).
- **Honey V1 `~/bin/hny talk` wire framing (verified via `od -tx1 -tc`):**
  - `<len> <kind>\n<payload>0 end\n` where `<kind>` is `value`, `bytes`, or `wall`; empty lines emit `0 end\n`.

## Falsifiable Predictions (Sealed BEFORE Editing Code)

### P1 — General `--talk` ABI Constants, `talk_ctx` Memory Layout & Backward Compatibility
1. `HSR_VERSION == "v1.4.0"` and `hsr_version == "v1.4.0"` remain 100% unchanged (preserving `t30_c18_runtime_talk_arena.hny`), while `HSR_GEN_TALK_VERSION == "v1.5.0"`.
2. Shared `C15` runtime IDs match exact `HSB_LB_*` values: `HSR_LB_ALLOC == 1`, `HSR_LB_TEXT2 == 12`, `HSR_LB_READ2 == 47`, `HSR_LB_BIG_TEXT == 61`, `HSR_LB_DEREF_CELL == 71`, `HSR_LB_ARENA_MARK == 82`, `HSR_LB_ARENA_RESET == 83`, `HSR_LB_ARENA_USED == 84`, `HSR_LB_TALK_FRAME == 85`.
3. `talk_ctx` buffers (`RX_BUF`, `LINE_BUF`, `OUT_BUF`) are strictly non-overlapping and sum exactly to `HSR_GCTX_SZ == 262144`: `HSR_GCTX_RX_BUF + HSR_GCTX_RX_CAP == HSR_GCTX_LINE_BUF`, `HSR_GCTX_LINE_BUF + HSR_GCTX_LINE_MAX + 1 == HSR_GCTX_OUT_BUF`, `HSR_GCTX_OUT_BUF + HSR_GCTX_OUT_INIT == HSR_GCTX_SZ`.
4. `HSR_GFN_ENT_SZ == 40`, `HSR_GL_FNTAB == 1000000`, `HSR_G_V0 == HSS_X86_VADDR + HSS_HDR_LEN == 4194424`.
5. `T33_GEN_META_ABI_PASS == 1`.

### P2 — Library-Ready Parser, Pre-Warm Safety Analyzer & Dispatch Table Emitter
1. `hsr_parse_talk_program(src, aa)` succeeds (`ok == 1`) BOTH on programs with `ask` statements AND on pure library files with **0 `ask` statements** (`asks == HSA_EMPTY`, `nfuncs >= 1`).
2. `hsr_fdef_prewarm_safe(fdef)` returns `1` for 0-arg pure constants (`TBL = [10, 20, 30]`, `K = 10 + 32`, `S = "इति"`), `0` for arity >= 1 (`fib(n)`), and `0` for unsafe 0-arg defs (`bad = 1 div 0`, `badm = 5 mod 0`, `loc = here at [0]`, `rf = read_file("x")`).
3. `hsr_emit_fntab_bin(fs, fn_offs, tab_off)` emits exact `[u64 fn_count][40B entries...][NUL-terminated UTF-8 names...]` with exact little-endian `name_vaddr`, `name_len`, `arity`, `fn_vaddr`, and `prewarm_flag` (verified byte-by-byte including UTF-8 Devanagari function names).
4. `T33_GEN_PARSER_FNTAB_PASS == 1`.

### P3 — General `--talk` x86-64 Engine Emitter & Complete Fixup Closure
1. `hsr_emit_gen_talk_engine(fn_cnt, prim_kb, reset_on)` emits a `C15`-compatible `[chunks_cons, end_off, lbls_cons]` engine starting with `mov r15, rsp` (`73, 137, 231`), size > 1,500 B.
2. `hsr_verify_gen_engine_link(fn_cnt, prim_kb, reset_on)` verifies that EVERY SINGLE rel32 fixup chunk in the general `--talk` engine resolves cleanly against either `HSR_LB_*` (`1..85`), `HSR_GL_FNTAB`, or an internal `HSR_GL_*` label (`missing == 0`, `ok == 1`).
3. `reset_on == 1` emits 10 bytes more than `reset_on == 0` (the two 5-byte `call HSR_LB_ARENA_RESET` instructions on `TURN_END` and `QUIT`).
4. `T33_GEN_ENGINE_PASS == 1`.

### P4 — Planted Faults & Epistemic Soundness Guards
1. Empty / 0-function source fails `hsr_parse_talk_program("", 0)` (`ok == 0`).
2. Unlabelled `until()` is strictly rejected by `hsr_parse_talk_program("walk(x) = until(step(x), done)", 0)` with `err == HSA_ERR_STEPPING`.
3. Unsafe 0-arg defs (`1 div 0`, `5 mod 0`, `here at [0]`, `read_file("x")`, `write_file("a", "b")`) are strictly excluded from pre-warming (`hsr_fdef_prewarm_safe == 0`).
4. Corrupted / truncated general `--talk` ELFs fail `hsr_verify_gen_talk_elf` (`== 0`).
5. `T33_GEN_FAULTS_PASS == 1`.

### P5 — Regression, Stepping, Collisions & Law L1 Gate
1. `tests/t30_c18_runtime_talk_arena.hny` passes 100% unchanged under `./hsc_gate.sh ... --orders 12 --assert-pass` (both minimal deps AND `--libs 19`).
2. `src/hsc_runtime_talk.hny` (`--pure-lib`) and `tests/t33_c18_general_talk_server.hny` pass `./hsc_gate.sh ... --orders 12 --assert-pass` (both minimal deps `C1+C5+C14+C18` AND `--libs 19`).
3. `audit_stepping.sh --strict --c7-check` on `src/hsc_runtime_talk.hny`, `progs/hsc_talk_compile_cli.hny`, and `tests/t33_c18_general_talk_server.hny` reports `unlabelled_until=0 c7_verified=1 status=CLEAN`.
4. Zero symbol collisions across all 19 HoneySpeakC libs + all 46 HoneySpeak libs + HoneySwarm (`collisions == 0`).

### P6 — Live Bare-Metal Multi-Turn ELF Proofs (Test 1 + Test 2)
1. **Self-hosted compilation:** `progs/hsc_talk_compile_cli.hny` compiles cleanly with `out/hsc_compile.elf` -> `/tmp/hsc_p2b_talk_compiler.elf`.
2. **Live Test 1 (Multi-function + Pre-warmed 0-arg Constant + Recursion + Heap Lists + UTF-8 Strings, 2,000 turns):**
   - Compiled ELF serves `TBL` (`[10, 20, 30]`), `fib(15)` (`610`), `mk_list(n)` (allocates heap lists every turn, including > 1 MiB overflow spill turns), `greet("World")` (`नमस्ते World!`), `greet("संसार")` (`नमस्ते संसार!`), `add2(-42, 100)` (`58`), `LIST`, `STATS`, `PING`, `QUIT`.
   - Every turn matches `~/bin/hny` bit-for-bit in exact Honey V1 `<len> value\n<payload>0 end\n` framing.
   - Unknown function (`CALL nope 1`) and wrong arity (`CALL fib 1 2`) emit framed `wall` + `0 end\n` and server stays alive for subsequent turns.
   - Across 2,000 turns allocating tens of MiB total: `STATS` reports `turns >= 2000`, `arena_used == 0`, `arena_resets >= 2000`, `munmaps == spills` (with `spills > 0` exercised!), and `/proc/<pid>/status` `VmRSS` exhibits **0 kB drift** from turn 10 to turn 2,000.
3. **Live Test 2 (Real HoneySpeak Layer-1 Sanskrit Sandhi Persistent Server):**
   - Tree-shaken `todeva(jn(fromany(a), fromany(b), 1))` from `honeyspeak/src/unified/core.hny` compiled with `/tmp/hsc_p2b_talk_compiler.elf` into a live bare-metal `--talk` daemon.
   - Live queries `CALL hs_sandhi "इति" "अपि"` -> `इत्यपि`, `CALL hs_sandhi "महा" "ईशः"` -> `महेशः`, `CALL hs_sandhi "रामः" "गच्छति"` -> `रामो गच्छति`, unquoted `CALL hs_sandhi इति अपि` -> `इत्यपि`, and `CALL hs_sandhi_iast "iti" "api"` -> `ityapi` all pass bit-exact vs `~/bin/hny` at sub-millisecond latency with dead-flat `VmRSS` (`0 kB` drift across 1,000 turns).
