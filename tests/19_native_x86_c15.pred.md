# Test 19 Pre-Run Prediction Sheet — HoneySpeakC Layer C15 General Native x86-64 ELF-64 Compiler (`src/hsc_native_x86.hny`, `यन्त्रसंकलकः` / `yantrasaṃkalakaḥ`)

**Sealed BEFORE creating or running `src/hsc_native_x86.hny` and `tests/t19_native_x86_c15.hny`.**

---

## 1. Architectural Contract (`C15`, prefix `hsb_` / `HSB_`)
- 100% Pure HoneySpeak / Honey V1 (ZERO Rust, ZERO C, ZERO C++, ZERO LLVM, ZERO GCC, ZERO Assembler, ZERO Linker, ZERO Python, ZERO JS).
- Compiles ANY valid `C14` AST directly into a standalone bare-metal Linux x86-64 ELF-64 executable via `C1` NUL-safe `bytes(val, nbytes)` and `O(1)` BigInt `rel32` fixup patching.
- Native bare-metal x86-64 features:
  - Multi-function call frames (`push rbp; mov rbp, rsp; ...; pop rbp; ret`), arbitrary call depth, forward calls (order-independent!), direct & mutual recursion.
  - Full exact Honey V1 signed 64-bit arithmetic: `+`, `-`, `*`, exact Euclidean `div` & `mod` (`(-7) div 3 == -3`, `(-7) mod 3 == 2`), $O(\log e)$ integer `^`, all 6 comparisons (`== != < <= > >=`), unary `-`, `zero(x)`, `abs(x)`, `min(a,b)`, `max(a,b)`.
  - Lazy short-circuiting conditional select (`[false_e, true_e] at [cond]` / `if(c, t, f)`) enabling terminating recursive functions on bare silicon.
  - Bare-metal 128-bit `pow_mod(b, e, m)` and $O(\log T)$ `jump_affine(a, b, seed, ticks, m)` intrinsics (`ticks = 10^12`).
  - Real Linux `SYS_write` `stdout` runtime: signed 64-bit decimal printing (`__hny_print_i64`, including `0`, negative numbers, and large 64-bit integers), raw UTF-8 Devanagari/IAST/ASCII string printing (`__hny_print_str`), and CLI integer argument parsing (`arg(1..8)` via `__hny_argv_i64`).
  - `17/17` bilingual Sanskrit dispatch (`hsb_cmd_id_v6` / `hsb_dispatch_v6`, adding ID 15 `वाक्यविन्यासः`/`vākyavinyāsaḥ` and ID 16 `यन्त्रसंकलकः`/`yantrasaṃkalakaḥ`).

## 2. Falsifiable Pre-Run Predictions (`tests/t19_native_x86_c15.hny` & Live Bare-Metal Execution)
1. **`T19_PATCH_ENC_PASS`:** `O(1)` BigInt `hsb_patch_i32le` patches arbitrary 4-byte offsets inside byte streams with zero length change and exact byte preservation elsewhere; x86-64 instruction encoders produce exact Intel SDM lengths and opcodes.
2. **`T19_COMPILE_CORE_PASS`:** Compiling multi-function programs, negative Euclidean `div`/`mod`, precedence, forward calls, recursion (`fact`, `fib`, `gcd`), UTF-8 Sanskrit strings (`"इत्यपि"`), `pow_mod`, `jump_affine`, and `arg(1)` produces valid `ELF-64` binaries (`hss_verify_elf64(bin, 62) == 1`, `ok == 1`).
3. **`T19_BILINGUAL_BITEXACT_PASS`:** A program written in Devanagari (`कार्यम् ... पृच्छ ...`) and its IAST equivalent (`kāryam ... pṛccha ...`) compile to **byte-for-byte identical ELF-64 binaries** (`hsi_bin_eq(elf_deva, elf_iast) == 1`)!
4. **`T19_PLANTED_FAULTS_PASS`:** Compiling invalid syntax, undefined function call, arity mismatch, or unlabelled `until()` returns `ok == 0` and empty binary (refused cleanly, never emits corrupt ELF); corrupting ELF magic/size caught by verifier.
5. **`T19_DISPATCH17_PASS`:** All `17/17` bilingual Sanskrit commands (`मधुवाक्संकलकः`..`यन्त्रसंकलकः`) match `Deva == IAST` identically in `hsb_cmd_id_v6` and `hsb_dispatch_v6`; unknown term returns `-1` / `""`.
6. **LIVE BARE-METAL LINUX x86-64 EXECUTION & BIT-EXACT `~/bin/hny` PARITY (`honeyspeakc.sh compile --verify`):**
   - Multi-function arithmetic + negative `div`/`mod` + `^` + comparisons + `[a,b] at [c]` + forward calls → **bit-for-bit identical `stdout`** vs `~/bin/hny run prog.hny --values`!
   - Recursive `fact(12) == 479001600`, `fib(20) == 6765`, `gcd(1071, 462) == 21`, mutual recursion `is_even(100) == 1`, `is_odd(100) == 0` → exact live `stdout`, exit `0`!
   - Bare-metal `jump_affine(3, 5, 7, 1000000000000, 1000003)` → exact `stdout` matching `hsi_affine_jump` (`10^{12}` ticks in `< 1 ms`)!
   - Bare-metal UTF-8 Devanagari/IAST `ask "इत्यपि"` + CLI args `./prog 17 25` (`ask arg(1) + arg(2)`) → exact UTF-8 `"इत्यपि"` and `"42"` on `stdout`!
   - `readelf -h -l` confirms valid `ELF64` `X86-64` `PT_LOAD` executable; `objdump` disassembles clean x86-64 instructions; `verify_all.sh 12` passes `0` failures including 13-tool `honeyspeakc` MCP (`hsc_compile`).
