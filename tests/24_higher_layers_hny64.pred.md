# Prediction Sheet 24 — HoneySpeakC v0.7.0 Higher-Layer HNY64 Tag-3 Runtime (Rationals, Bare-Metal FIPS 180-4 SHA-256, Holdings & $O(\log T)$ Circulant Jumps)

- **Date (UTC):** 2026-12-28
- **Target Files:** `src/hsc_ast_parser.hny` (C14 v0.7.0), `src/hsc_native_x86.hny` (C15 v0.7.0), `tests/t21_higher_layers_hny64.hny`
- **Hard Constraint:** 100% Pure HoneySpeak / Honey V1 (`0` Rust, `0` C/C++, `0` LLVM/GCC/Assembler/Linker, `0` Python, `0` JS). Every unavoidable `until()` inside `C14`/`C15` annotated (`-- choice <sym>:`), `0` unlabelled `until()`, Law L1 `--orders 12` (`0 walls`, `0 choices`), `0` symbol collisions across all 15 HSC + 46 HS + 30 HSW libraries + `swarm134.hny`.

## Falsifiable Pre-Run Predictions

1. **Backward Compatibility & Version Preservation:**
   - `HSA_VERSION == "v0.5.0"`, `HSA_V6_VERSION == "v0.6.0"`, `HSA_V7_VERSION == "v0.7.0"`.
   - `HSB_VERSION == "v0.5.0"`, `HSB_V6_VERSION == "v0.6.0"`, `HSB_V7_VERSION == "v0.7.0"`.
   - `HSB_LB_RT_MAX == 27` and `length(HSB_R6_OFFS) == 28` preserved for `t20`; `HSB_LB_RT7_MAX == 44` and `length(HSB_R7_OFFS) == 45` added for `v0.7.0` runtime dispatch.
   - `t18`, `t19`, `t20`, and `t21` ALL pass `hsc_gate.sh` (`ADMITTED`, `--orders 12 --assert-pass`, `0 walls`, `0 choices`) both standalone and merged `--libs 15`.

2. **Layer C14 (`src/hsc_ast_parser.hny`) `after` Operator:**
   - Recognizes `after`, Devanagari `अनन्तरम्`, and IAST `anantaram` as `HSA_TK_AFTER` (`29`) -> `HSA_OP_AFTER` (`15`) with precedence `55` (higher than `+ - * div mod ^` and unary `-`, lower than `at` at `60`).
   - Emits `[HSA_ND_BIN, HSA_OP_AFTER, lhs, rhs]`.
   - `holding(ord, [1]) after i`, `acc + bit * (holding(ord, [1]) after i)`, and bilingual `Deva == IAST` parse identically and compile to bit-exact ELFs.

3. **Tag-3 (`11`) Extended Heap Objects (`ptr = val - 3`, 8-byte aligned) in `HNY64` (`C15`):**
   - **`kind = 1` Exact Rationals (`[qword 1, i64 num, i64 den]`):**
     - `ratio(p, q)` reduces by `gcd(|p|, |q|)` with `den >= 1`, negating both when `q < 0`, and exits cleanly with wall code `3` when `q == 0`.
     - `ratio_num(r)` / `ratio_den(r)` return tagged numerator/denominator for both Rationals and Tag-0 Ints (`n` -> `n, 1`).
     - Mixed Int/Ratio `+`, `-`, `*`, unary `-`, `<`, `<=`, `>`, `>=`, `==`, `!=` produce exact reduced results (using a 2-instruction Int fast path and exact 128-bit cross-multiplied comparisons); `ratio(2, 1) == 2` is `1` and `sd_dial_c2(4, ratio(1, 2), ratio(1, 3))` equals `1/5`.
     - `__hny_print_val` prints `num` when `den == 1`, else `num/den`.
   - **`kind = 2` Bare-Metal FIPS 180-4 SHA-256 (`[qword 2, u8 hash[32]]`):**
     - `digest(txt)` runs pure x86-64 FIPS 180-4 SHA-256 with embedded 288-byte `H0`/`K` constant table inside `HSB_RT_BLOCK`, returning `[2, hash[32]]` at `ptr + 3`.
     - `text(digest(txt), 16)` formats all 32 bytes as 64-char lowercase hex Tag-2 Text, matching `sha256sum` and `~/bin/hny` bit-for-bit on `""`, `"abc"`, 100-byte multi-block input, and UTF-8 Devanagari `"इत्यपि"`.
     - `digest(a) == digest(b)` compares all 32 bytes; `__hny_print_val` prints 64-char lowercase hex.
   - **`kind = 3` Engine & Modular Ring Holdings (`[qword 3, u64 m, u64 w, i64/u64 cells[w]]`):**
     - `holding(ord, list)` matches Honey V1 engine holdings (`w = ord`, `m = 0`, zero-padded to `ord`, wall exit `3` if `ord < 1` or `len(list) > ord`).
     - `holding_mod(m, list)` and `read(h, p, k)` construct modular ring holdings (`m >= 2`, cells normalized into `[0, m-1]`).
     - `h after T` cyclically right-shifts `out[i] = in[(i - T) mod w]` (including negative `T`).
     - `h1 + h2`, `h1 - h2`, `scalar * h`, `h * scalar`, `-h` operate element-wise (exact `i64` when `m == 0`, mod `m` when `m >= 2`).
     - `holding_jump(h, c0, cr, cl, bias, ticks)` executes exact $O(w^2 \log T)$ circulant kernel binary squaring + affine bias accumulation for $T = 10^{12}$ in `< 1 ms`, matching `~/bin/hny` reference bit-for-bit.
     - `total(x)` sums all cells of a Holding or Tag-1 List; `length(h)` returns `w`; `h at "steps"` returns cells as a Tag-1 List; `h at [i]` / `h at i` returns `cells[i mod w]`; `__hny_print_val` prints `[c0, c1, ...]`.

4. **Real Unmodified Higher-Layer HoneySpeak Live Verification (4 Bare-Metal ELFs):**
   - **Unit ELF:** Exact `ratio` arithmetic/comparisons/`sd_dial_c2` + `ratio(1, 0)` exit 3; bit-exact SHA-256 `digest` vs `sha256sum` & `~/bin/hny` (`""`, `"abc"`, 100-byte, `"इत्यपि"`); `holding_jump` at $T = 10^{12}$ matching `~/bin/hny` in `< 1 ms`; `holding after 3` + `total` + `at "steps"`.
   - **Layer 3 Pāṇinian Grammar ELF (`core.hny` + `rupa_engine.hny`):** Tree-shaken real verb/noun inflection (`lat`, `noun`, `form`, `passive`) compiled directly to bare-metal x86-64 ELF, verifying `Deva == IAST == ~/bin/hny` bit-for-bit.
   - **Layer 10 Script-Invariant SHA-256 ELF (`core.hny` + `native_sound_agent.hny`):** Tree-shaken `nsa_msg_digest_hex` + `nsa_msg_agree` compiled directly to bare-metal x86-64 ELF, verifying `"धर्मक्षेत्रे कुरुक्षेत्रे"` == `"dharmakṣetre kurukṣetre"` == `~/bin/hny` bit-for-bit.
   - **Layer 10 Pure-HoneySpeak RIFF/WAVE PCM Synthesizer ELF:** Compiled pure-HoneySpeak WAV synthesizer emitting a valid RIFF/WAVE/fmt/data PCM `.wav` file via `write_file`, verified for exact size, RIFF/WAVE headers, and non-zero 16-bit PCM audio samples.

5. **Planted Faults:**
   - Wrong arity for `ratio(1)` / `digest()` / `holding(4)` / `holding_jump(h, 1)` -> refused cleanly at compile time (`HSB_ERR_ARITY` / `HSB_ERR_UNDEF_FN`).
   - Runtime `ratio(1, 0)` -> exits with Honey epistemic wall code `3`.
   - Runtime `holding(2, [1, 2, 3])` -> exits with Honey epistemic wall code `3`.
