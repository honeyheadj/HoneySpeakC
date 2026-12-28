# Pre-Run Prediction Sheet 34: HoneySpeakC Layer C18 (`वार्ताकोशः` / `vārtākośaḥ`) — Turn-Scoped `HNY64` Arena Allocator & Overflow `SYS_munmap` Reclamation, Bare-Metal x86-64 `--talk` Coprocess Protocol, & `C14` AST Optimizer

- **Date:** 2026-12-28
- **Repository:** `/home/kingchipo/AGDEV/honeyspeakc/`
- **Target Layer:** `C18` (`src/hsc_runtime_talk.hny`, `v1.4.0`), depending ONLY on `C1 + C5 + C14` (`src/hsc_ir.hny`, `src/hsc_silicon.hny`, `src/hsc_ast_parser.hny`)
- **CLI Builder:** `progs/hsc_talk_demo.hny` (compiled via `out/hsc_compile.elf` -> `/tmp/hsc_p3_talk_builder.elf` -> `/tmp/hsc_p3_talk_server.elf` & `/tmp/hsc_p3_talk_leak.elf`)
- **Test Suite:** `tests/t30_c18_runtime_talk_arena.hny`
- **Hard Laws:** 100% Pure HoneySpeak + POSIX Bash (0 Rust, 0 C, 0 C++, 0 LLVM, 0 Python, 0 JS); Law L1 `--orders 12 --assert-pass`; 0 unlabelled `until()`; 0 symbol collisions across all 15 `honeyspeakc` libs + all 46 `honeyspeak` libs.

## Verified Upstream Contracts (Probed Pre-Test)
- **`C15` `r13` control block (`src/hsc_native_x86.hny` v1.3.0):**
  - `[r13 + 0]` = `heap_end`, `[r13 + 8]` = `place_ctx`, `[r13 + 16]` = `cache_sz >= 65536`, `[r13 + 24]` = `mt_pool`; 0-arg memoization starts at `(idx + 2) * 16 = 32` (`HSB_LB_RT13_MAX == 81`).
  - `C18` Arena Control Block occupies `[r13 + 32 .. r13 + 111]` (10 qwords, all signed `disp8`), shifting Phase-2 C15 memoization base to `(idx + 7) * 16 = 112` and reserving routine IDs `#82..#85` (`HSR_LB_ARENA_MARK = 82`, `HSR_LB_ARENA_RESET = 83`, `HSR_LB_ARENA_USED = 84`, `HSR_LB_TALK_FRAME = 85`).
- **Honey V1 `~/bin/hny talk` wire framing (verified via `od -tx1 -tc`):**
  - Each reply frame is `<byte_len> <kind>\n<payload>` (NO extra newline after `<payload>`), where `<kind>` is `value`, `bytes`, or `wall`, followed by sentinel `0 end\n`. Empty lines emit `0 end\n`.
- **Honey V1 `div`/`mod` wall semantics (verified via `~/bin/hny talk --values`):**
  - `div` and `mod` require divisor `b >= 1` (`b <= 0` is ALWAYS a wall). Euclidean floor quotient & non-negative remainder: `(-7) div 3 == -3`, `(-7) mod 3 == 2`.

## Falsifiable Predictions (Sealed BEFORE Writing/Running `tests/t30_c18_runtime_talk_arena.hny`)

### P1 — Layer C18 Metadata, ABI Constants & Drop-In x86-64 Runtime Routines (`#1` & `#82..#85`)
1. `HSR_VERSION == "v1.4.0"`, `hsr_is_cmd("वार्ताकोशः") == 1`, `hsr_is_cmd("vārtākośaḥ") == 1`, `hsr_is_cmd("other") == 0`.
2. `HSR_R13_OFF_SLAB_HEAD == 32`, `HSR_R13_OFF_MARK_PTR == 40`, `HSR_R13_OFF_MARK_END == 48`, `HSR_R13_OFF_MARK_SLAB == 56`, `HSR_R13_OFF_SPILL_BYTES == 64`, `HSR_R13_OFF_RESETS == 72`, `HSR_R13_OFF_PEAK_BYTES == 80`, `HSR_R13_OFF_CUM_BYTES == 88`, `HSR_R13_OFF_SPILLS == 96`, `HSR_R13_OFF_MUNMAPS == 104`, `HSR_R13_MEMO_BASE == 112`.
3. `HSR_LB_ARENA_MARK == 82`, `HSR_LB_ARENA_RESET == 83`, `HSR_LB_ARENA_USED == 84`, `HSR_LB_TALK_FRAME == 85`, `HSR_LB_RT14_MAX == 85`.
4. `hsr_verify_arena_rt == 1`: all 5 drop-in x86-64 routines (`hsr_emit_arena_alloc`, `hsr_emit_arena_mark`, `hsr_emit_arena_used`, `hsr_emit_arena_reset`, `hsr_emit_talk_frame`) are non-empty, end in x86-64 `ret` (`0xC3 = 195`), and contain exact Linux `syscall` (`0x0F 0x05`) encodings where required (`alloc`, `reset`, `talk_frame`).
5. `T30_META_RT_PASS == 1`.

### P2 — Pure-HoneySpeak Abstract Arena State Machine (`hsr_sim_arena_*`) Mathematical Invariants
1. **Steady-state fast path:** marking, allocating 24 B + 96 B + 1,024 B inside a 1 MiB primary slab yields `used == 1144`, `live_slabs == 0`, `spills == 0`; after `reset`, `used == 0`, `heap_ptr == mark_ptr`, `resets == 1`, `peak == 1144`, `cum == 1144`.
2. **Multi-slab overflow spill & `SYS_munmap` conservation:** allocating 400 KiB + 1,024 KiB + 2,048 KiB + 512 KiB in a single turn over a 1 MiB primary slab (64 KiB `slab_min`) triggers overflow slabs (`spills >= 3`, `live_slabs == spills`), tracks exact byte-accurate `used == (400 + 1024 + 2048 + 512) * 1024 == 4079616` across all slabs, and after `reset` restores `live_slabs == 0`, `used == 0`, `munmaps == spills`, `unmapped_bytes >= (1024 + 2048 + 512) * 1024`, `heap_ptr == mark_ptr`, `heap_end == mark_end`.
3. **Pre-mark persistent preservation:** allocating a 4,096 B persistent object *before* `mark`, then running a turn allocating 2,048 KiB + `reset`, restores `heap_ptr == initial_base + 4096` (preserving persistent data while reclaiming 100% of turn allocations).
4. **Multi-turn conservation:** across 4 consecutive mixed turns (small + overflow + small + overflow), `resets == 4`, `live_slabs == 0`, `used == 0`, `spills == munmaps`, `cum == sum(all turn bytes)`, `peak == max(turn bytes)`.
5. `T30_SIM_ARENA_PASS == 1`.

### P3 — Bare-Metal Linux x86-64 `--talk` Coprocess ELF Emitter & Checksum Oracle
1. `hsr_emit_talk_elf(1024, 64)` produces a valid Linux x86-64 `ELF-64` executable (`hsr_verify_talk_elf == 1`, `hss_verify_elf64(..., HSS_EM_X86_64) == 1`, size > 2,500 B).
2. `hsr_emit_talk_elf_ex(1024, 64, 0)` (A/B leak control) also emits a valid x86-64 `ELF-64` strictly smaller than `reset_on=1` by 10 bytes (two 5-byte `call HSR_TL_RESET` instructions omitted).
3. Closed-form O(1) `ALLOC` checksum oracle matches exact bare-metal execution: `hsr_alloc_cksum(1) == 23200`, `hsr_alloc_cksum(512) == 454304726`, `hsr_alloc_cksum(1024) == 818677073`, `hsr_alloc_cksum(2048) == 277624623`.
4. `T30_TALK_ELF_PASS == 1`.

### P4 — `C14` AST Optimization Pass (`hsr_opt_prog`, `hsr_opt_expr`, `hsr_inline_leaves`, `hsr_ast_cost`)
1. **Constant folding on `HSA_ND_BIN` & `HSA_ND_NEG`:** folds `+`, `-`, `*`, `div` (`b >= 1`), `mod` (`b >= 1`), `==`, `!=`, `<`, `<=`, `>`, `>=`, and unary negation (including Euclidean `(-7) div 3 -> -3`, `(-7) mod 3 -> 2`, `-(0 - 9) -> 9`) into single `[HSA_ND_INT, val]` nodes (`cost == 1`).
2. **Algebraic identity elimination & strength reduction:** `x + 0 -> x`, `0 + x -> x`, `x - 0 -> x`, `x * 1 -> x`, `1 * x -> x`, `x * 0 -> 0`, `0 * x -> 0`, `x div 1 -> x`, `0 - (0 - x) -> x` all reduce to their canonical minimal AST (`cost == 1`).
3. **Constant-condition dead-branch elimination on `HSA_ND_SEL`:** both Devanagari (`यदि 1 तर्हि a अन्यथा b -> a`, `यदि 0 तर्हि a अन्यथा b -> b`) and IAST (`yadi 1 tarhi a anyathā b -> a`, `yadi 0 tarhi a anyathā b -> b`) and `[b, a] at [1] -> a` eliminate dead branches cleanly.
4. **Safe 0/1-arg pure leaf function inlining + post-inline folding:** `sq(x) = x * x`, `inc(x) = x + 1`, `k0 = 20 + 22`, `ask inc(sq(7)) + k0` reduces completely to `[HSA_ND_INT, 92]` (`ask_cost: 9 -> 1`), and overall program AST node count shrinks by `>= 50%` on benchmark programs.
5. `T30_AST_OPT_PASS == 1`.

### P5 — Planted Faults & Soundness Guards
1. **Division/modulo wall preservation:** `1 div 0`, `5 mod 0`, `7 div (0 - 3)`, `7 mod (0 - 3)`, AND `(1 div 0) * 0` MUST NOT fold to an integer constant — their `HSA_ND_BIN` division/modulo node MUST remain preserved so runtime wall exit `3` is never dropped!
2. **Unsafe inlining rejection:** recursive function (`rec(n) = यदि n <= 0 तर्हि 1 अन्यथा rec(n - 1)`), `here`-dependent place rule (`loc(u) = u + (here at [0])`), and 2-arg function (`add2(a, b) = a + b`) MUST NOT be placed in the inline leaf table (`hsr_collect_leaves`).
3. **Corrupted/truncated ELF rejection:** corrupting byte 0 (`0x7f -> 0x00`), corrupting machine field byte 18, or truncating the talk ELF to 100 bytes MUST make `hsr_verify_talk_elf == 0`.
4. **Negative arena request safety:** `hsr_sim_arena_alloc(st, 0 - 16, 65536)` leaves arena state unchanged (`used == 0`, `live_slabs == 0`).
5. **Unlabelled `until()` rejection:** `hsa_parse_program` still rejects unannotated `until()` with `HSA_ERR_STEPPING`, and `audit_stepping.sh --strict --c7-check src/hsc_runtime_talk.hny progs/hsc_talk_demo.hny` reports `unlabelled_until=0 c7_verified=1 status=CLEAN`.
6. `T30_PLANTED_FAULTS_PASS == 1`.

### P6 — Live Bare-Metal 2,000-Turn Flat-RAM Proof & Law L1 Gate
1. Live `/tmp/hsc_p3_talk_server.elf` executes 2,000 consecutive mixed turns (`500× ALLOC 2048` + `500× ALLOC 512` + `500× FIB 80` + `500× ADD`, `1,311,060,000 B` = `1.25 GiB` cumulative) with `0` framing/checksum errors, flat `VmRSS` (`<= 2,048 kB` and `0 kB` drift between turn 10 and turn 2,000), `arena_used == 0`, `arena_resets == 2000`, `spills == 500`, `munmaps == 500`.
2. A/B leak control `/tmp/hsc_p3_talk_leak.elf` (`reset_on=0`) over 60 turns of `ALLOC 2048` exhibits monotonic `VmRSS` growth `> 100,000 kB` (`spills == 60`, `munmaps == 0`), proving real physical page commitment and real `SYS_munmap` reclamation.
3. `tests/t30_c18_runtime_talk_arena.hny` passes Law L1 `--orders 12 --assert-pass` BOTH on `C1+C5+C14+C18` alone AND on all 15 `honeyspeakc` libs + `C18`, with `0` collisions across all 15 `honeyspeakc` libs + all 46 `honeyspeak` libs.
