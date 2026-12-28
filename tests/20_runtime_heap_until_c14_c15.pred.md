# Prediction Sheet 20 — HoneySpeakC v0.6.0 C14+C15 Tagged HNY64 Runtime, Heap Lists, UTF-8 Texts & Compiled `until(...)`

- **Date (UTC):** 2026-12-28
- **Target Files:** `src/hsc_ast_parser.hny` (C14 v0.6.0), `src/hsc_native_x86.hny` (C15 v0.6.0), `tests/t20_runtime_heap_until.hny`
- **Hard Constraint:** 100% Pure HoneySpeak / Honey V1 (`0` Rust, `0` C/C++, `0` LLVM, `0` Assembler, `0` Python, `0` JS). Every unavoidable `until()` inside C14/C15 annotated (`-- choice <sym>:`), `0` unlabelled `until()`, Law L1 `--orders 12` (`0 walls`, `0 choices`), `0` symbol collisions across all 91 native / 149 ecosystem libraries.

## Falsifiable Pre-Run Predictions

1. **Tagged 64-bit `HNY64` ABI & `SYS_mmap` Bump Heap (Zero `libc`):**
   - Low 2-bit tag convention: `00` = signed 62-bit integer (`v << 2`), `01` = 8-byte-aligned heap List (`ptr + 1`, `[u64 len][qword elem_0..elem_{len-1}]`), `10` = 8-byte-aligned heap/static Text (`ptr + 2`, `[u64 len][raw UTF-8 bytes][NUL]`).
   - `_start` maps a 128 MiB anonymous RW arena via Linux `SYS_mmap` into `r14` and saves initial `rsp` in `r15`.
   - All Phase 1 (`v0.5.0`) tests (`t18`, `t19`, arithmetic, Euclidean `div`/`mod`, `^`, `pow_mod`, `jump_affine(10^12)`, direct & mutual recursion, UTF-8 Devanagari stdout, CLI `arg(1..8)`, Deva == IAST ELF identity) continue to pass identically.

2. **Dynamic Lists, UTF-8 Texts, `length`, `text(...)`, `==`/`!=`, and Full `at` Semantics:**
   - List literals (`[]`, `[1, 2, 3]`, nested `[["k", 10], ["v", 20]]`) allocate on the `r14` heap and print as `[1, 2, 3]`.
   - `length(x)` works on BOTH Lists and UTF-8 Texts (`length([10, 20, 30]) == 3`, `length("इति") == 9`).
   - `text(n)` builds a 1-byte Text; `text([a, b, 65, "इति"])` flattens mixed Texts and byte Ints; `text(n, 10)` and `text(n, 16)` format decimal/hex strings.
   - `t at i` reads byte `i` of Text `t`; `t at [i, j]` allocates the clamped UTF-8 byte slice `t[i..j]`.
   - `L at [i]` ALWAYS performs positional indexing even on lists of 2-element pairs; `L at k` performs association-list lookup (`__hny_eq`) when `L` is a non-empty list of 2-element pairs, else positional indexing. Out-of-bounds `[0] at 1` exits cleanly with wall code `3`.
   - `==` and `!=` compare Integers, UTF-8 Texts byte-for-byte, and Lists structurally (`"इत्यपि" == "इत्यपि"` -> `1`, `[1, [2, 3]] == [1, [2, 3]]` -> `1`).

3. **Epistemic Stepping Enforcement & Hardware `until(step(...), done)` Compilation:**
   - Unannotated `until(...)` under default `hsa_parse_program(src)` is STILL refused with `HSA_ERR_STEPPING` (`2`).
   - A definition preceded by `-- choice <tag>: <reason>` (or parsed via `hsa_parse_program_ex(src, 1)` / `--allow-until`) parses `until(step(init...), done)` into `HSA_ND_UNTIL` and compiles to a real x86-64 hardware loop returning the final heap state List (indexable via `until(...) at k`).

4. **General Systems & Zero-Alloc Buffer Primitives (`arg_str`, `argc`, `read_file`, `write_file`, `buf_new`, `buf_set`, `str_hash`, `str_slice_eq`, `bcat_*`, `bytes`):**
   - Live compiled ELF reads CLI strings via `arg_str(1)`/`argc()`, reads a file via `read_file`, writes a file via `write_file`, mutates a flat buffer via `buf_new`/`buf_set`, hashes & compares slices via `str_hash`/`str_slice_eq`, builds output via `bcat_new`/`bcat_push`/`bcat_byte`, and emits raw UTF-8 with `ask bytes(...)` (no extra newline).

5. **Chunked `O(N log N)` Codegen & Fixup Linker:**
   - `C15` emits code into O(1) cons-chunks and merges via balanced binary tree folding with zero BigInt division during rel32 fixup patching, compiling multi-kilobyte programs cleanly.

6. **Planted Fault Refusal:**
   - Unannotated `until(...)` -> refused (`HSA_ERR_STEPPING`).
   - Undefined `step` or `done` function inside `until(...)` -> refused (`HSB_ERR_UNDEF_FN`).
   - Arity mismatch on `until` `step`/`done` -> refused (`HSB_ERR_ARITY`).
   - Runtime out-of-bounds `[0] at 1` -> exits non-zero (`3`).
