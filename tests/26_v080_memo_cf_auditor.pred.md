# Prediction Sheet 26 — HoneySpeakC v0.8.0 C14/C15 Parity (`r13` 0-Arg Memoization, Growable `SYS_mmap` Heap, Exact Continued Fractions `quotients`/`convergents`) & Self-Hosted Native Stepping Auditor (`progs/audit_stepping.hny`)

- **Date (UTC):** 2026-12-28
- **Target Files:**
  - `src/hsc_ast_parser.hny` (C14 v0.8.0)
  - `src/hsc_native_x86.hny` (C15 v0.8.0)
  - `tests/t22_v080_memo_cf.hny`
  - `progs/audit_stepping.hny` -> `out/hsc_audit_stepping.elf`
- **Hard Constraint:** 100% Pure HoneySpeak / Honey V1 (`0` Rust, `0` C/C++, `0` LLVM/GCC/Assembler/Linker, `0` Python, `0` JS). Every unavoidable `until()` annotated (`-- choice <sym>:`), `0` unlabelled `until()`, Law L1 `--orders 12` (`0 walls`, `0 choices`), `0` symbol collisions across all 15 HSC + 46 HS + 30 HSW libs + `swarm134.hny`.

## Falsifiable Pre-Run Predictions

1. **Backward Compatibility & Version Constants:**
   - `HSA_VERSION == "v0.5.0"`, `HSA_V6_VERSION == "v0.6.0"`, `HSA_V7_VERSION == "v0.7.0"`, `HSA_V8_VERSION == "v0.8.0"`.
   - `HSB_VERSION == "v0.5.0"`, `HSB_V6_VERSION == "v0.6.0"`, `HSB_V7_VERSION == "v0.7.0"`, `HSB_V8_VERSION == "v0.8.0"`.
   - `HSB_LB_RT_MAX == 27`, `length(HSB_R6_OFFS) == 28`, `HSB_LB_RT7_MAX == 44`, `length(HSB_R7_OFFS) == 45`, `HSB_LB_RT8_MAX == 46`, `length(HSB_R8_OFFS) == 47`.
   - `t18`, `t19`, `t20`, `t21`, AND `t22` ALL pass `hsc_gate.sh` (`ADMITTED`, `--orders 12 --assert-pass`, `0 walls`, `0 choices`) both standalone and merged `--libs 15`.
   - Pure library gates on `src/hsc_ast_parser.hny` and `src/hsc_native_x86.hny` pass at `--orders 12`; `0` symbol collisions internally and across all unified ecosystem libraries.

2. **Dynamic Growable `SYS_mmap` Heap & `r13` Preservation Across All 46 Runtime Routines:**
   - `_start` maps initial `256 MiB` anonymous RW region -> `r13 = rax`, stores `rax + 268435456` at `[r13 + 0]`, and sets `r14 = r13 + cache_sz` where `cache_sz = max(65536, (((fn_cnt + 2) * 16 + 4095) div 4096) * 4096)`.
   - `__hny_alloc(rdi)` rounds `rdi` up to 8 bytes, fast-checks `r14 + rdi <= [r13 + 0]` without clobbering any caller register (`rcx, rdx, rsi, r8, r9, r10, r11`), and on slow path saves all 8 caller-live registers, calls `SYS_mmap(max(268435456, rdi + 65536))` (exiting with Honey wall code `3` on `< 0`), updates `r14` and `[r13 + 0]` while keeping `r13` pinned to the metadata/cache base, restores registers, and returns the 8-byte aligned pointer.
   - All runtime routines touching `r13` (`__hny_eq`, `__hny_at`, `__hny_text1`, `__hny_print_val`, `__hny_read_file`, `__hny_write_file`, `__hny_digest`, `__hny_holding_jump`) preserve `r13` both on return AND across every internal call to `__hny_alloc` / recursive `__hny_print_val`.
   - Live bare-metal x86-64 ELF allocating `> 256 MiB` (e.g. `40 * 8 MiB = 320 MiB` via repeated `buf_new(1000000)`) succeeds cleanly with exit code `0` and intact data (triggering dynamic `SYS_mmap` slab refill without segfault).

3. **`r13` 0-Arg Constant Memoization Table:**
   - Every compiled 0-arg user definition (`arity == 0`, 1-based slot `fi = idx + 1`, offset `fi * 16`) checks `[r13 + fi * 16]`: on cache hit (`!= 0`), loads `[r13 + fi * 16 + 8]` into `rax` and returns immediately without re-evaluating or re-allocating; on miss (`0`), evaluates body, stores result in `[r13 + fi * 16 + 8]`, sets `[r13 + fi * 16] = 1`, and returns.
   - Live bare-metal ELF repeatedly accessing a large 0-arg constant list (`BIG_TBL` of 64 elements across 50,000 loop iterations) executes in milliseconds with 0 re-allocation and matches `~/bin/hny` bit-for-bit.

4. **Exact Euclidean Continued Fractions (`quotients` `#45` & `convergents` `#46`):**
   - Live bare-metal x86-64 ELF matches `~/bin/hny` bit-for-bit on ALL cases:
     - `quotients(5) == [5]`, `quotients(0) == [0]`, `quotients(-5) == [-5]`
     - `quotients(ratio(7, 3)) == [2, 3]`
     - `quotients(ratio(-7, 3)) == [-3, 1, 2]`
     - `quotients(ratio(3, 7)) == [0, 2, 3]`
     - `quotients(ratio(1, 2)) == [0, 2]`, `quotients(ratio(-1, 2)) == [-1, 2]`
     - `quotients(ratio(355, 113)) == [3, 7, 16]`, `quotients(ratio(-355, 113)) == [-4, 1, 6, 16]`
     - `convergents(5) == [5]`, `convergents(0) == [0]`, `convergents(-5) == [-5]`
     - `convergents(ratio(7, 3)) == [2, 7/3]`
     - `convergents(ratio(-7, 3)) == [-3, -2, -7/3]`
     - `convergents(ratio(3, 7)) == [0, 1/2, 3/7]`
     - `convergents(ratio(355, 113)) == [3, 22/7, 355/113]`
     - `convergents(ratio(-355, 113)) == [-4, -3, -22/7, -355/113]`
   - Non-Int/non-Ratio input (`quotients("abc")`, `convergents([1, 2])`) exits cleanly with Honey wall code `3`.
   - Wrong arity (`quotients()`, `quotients(1, 2)`, `convergents()`, `convergents(1, 2)`) refused at compile time with `HSB_ERR_UNDEF_FN`.

5. **Self-Hosted Pure-HoneySpeak Native Stepping Auditor (`progs/audit_stepping.hny` -> `out/hsc_audit_stepping.elf`):**
   - Compiled directly from pure HoneySpeak via `/tmp/hsc_v070_seed.elf` in milliseconds (`0` Rust/C/Python/JS).
   - `audit_stepping.sh --strict --c7-check src/ progs/audit_stepping.hny` reports `unlabelled_until=0 c7_verified=1 status=CLEAN`.
   - Supports BOTH single-file CLI (`out/hsc_audit_stepping.elf <file.hny>`) printing `STEP_FILE\t<defs>\t<total_until>\t<tagged_until>\t<unlabelled_until>\t<first_unlabelled_line_or_0>\t<first_unlabelled_sym_or_->` AND batch manifest CLI (`out/hsc_audit_stepping.elf --manifest <paths_file> <out_tsv>`).
   - 100% exact count match (`files`, `defs`, `total_until`, `tagged_until`, `unlabelled_until`) AND exact unlabelled sample match (`path:line: sym`) against `audit_stepping.sh --ecosystem --json` across ALL 3 ecosystem layers (`layer1_honeyspeak`, `layer2_honeyspeakc`, `layer3_honeyswarm`)!
   - Planted fault: synthetic `.hny` file with 1 unlabelled `until(...)` is detected with `unlabelled_until=1` and exact line number + symbol name.
