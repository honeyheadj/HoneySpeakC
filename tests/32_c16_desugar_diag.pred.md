# Pre-Run Prediction Sheet 32: HoneySpeakC Layer C16 — Bilingual Sanskrit Frontend, Canonical Lowerer (`संस्कारकः`) & `file:line:col` Diagnostic Engine

- **Date:** 2026-12-28
- **Repository:** `/home/kingchipo/AGDEV/honeyspeakc/` (Layer `C16`: `src/hsc_desugar.hny` + `progs/hsc_desugar_cli.hny`) + `/home/kingchipo/AGDEV/honeyspeak/` (`examples/23_bilingual_sanskrit_native.hny` + `fuzz/r48_v220_desugar_bilingual.hny`)
- **Layer / Prefix:** `C16` (`hsd_` / `HSD_`, CLI driver `hsdc_` / `HSDC_`), depends ONLY on `C1` (`src/hsc_ir.hny`) + `C14` (`src/hsc_ast_parser.hny`)
- **Hard Laws:** 100% Pure HoneySpeak + POSIX Bash (0 Rust, 0 C, 0 C++, 0 LLVM, 0 Python, 0 JS); Law L1 `--orders 12 --assert-pass`; `0` unlabelled `until()` (`audit_stepping.sh --strict --c7-check CLEAN`); `0` symbol collisions across all 16 `honeyspeakc` libs + 46 `honeyspeak` libs + `HoneySwarm`.

## Falsifiable Predictions (Sealed BEFORE Running `t28_c16_desugar_diag.hny` or Bare-Metal `/tmp/hsc_p1_desugar.elf`)

### P1 — Metadata, Pure-Library Hygiene, Zero Stepping Debt & Zero Collisions
1. `HSD_VERSION == "v0.1.0"`, `hsd_version == "v0.1.0"`, `HSD_BUILTIN_CNT == 13`, and `hsd_bilingual_table_ok == 1` (all 13 Sanskrit builtins + all 11 bilingual keywords/operators map identically from Devanagari and IAST to canonical Honey V1).
2. `audit_stepping.sh --strict --c7-check src/hsc_desugar.hny progs/hsc_desugar_cli.hny` reports `unlabelled_until=0 c7_verified=1 status=CLEAN`.
3. `src/hsc_desugar.hny` has `0` symbol collisions against all 15 existing `honeyspeakc` libs, all 46 `honeyspeak` libs, and all `HoneySwarm` libs, and passes `hsc_gate.sh --standalone --extra src/hsc_ir.hny --extra src/hsc_ast_parser.hny --pure-lib --orders 12`.

### P2 — Multi-Line Expression Folding & Exact Line-Number Map (`hsd_fold_lines`, `hsd_line_map`)
1. Multi-line balanced `(...)` / `[...]`, trailing `=` / operator / keyword lines, and indented continuation lines (`+ ...`, `तर्हि ...`, `अन्यथा ...`, `tarhi ...`, `anyathā ...`, `अन्तः ...`, `antaḥ ...`) fold cleanly into single logical Honey V1 statements.
2. `hsd_line_map(src)` preserves exact 1-based `[stmt_idx, start_lno, end_lno]` spans for every folded logical statement (e.g., a 6-line function spans `[1, 2, 7]`, followed by `ask` on line 8 spanning `[2, 8, 8]`).
3. Standalone and inline `-- choice <RULE>: <why>` stepping annotations survive folding and lowering intact.

### P3 — Hygienic Local Lexical Bindings (`स्थापय` / `sthāpaya` / `let`)
1. `स्थापय x = expr1 अन्तः expr2`, `sthāpaya x = expr1 antaḥ expr2`, and `let x = expr1 in expr2` produce 100% byte-for-byte identical lowered canonical Honey V1 output.
2. Nested `let` chains (`let a = x + 1 in let b = a * 2 in a + b`), `let` inside `expr1` (`let a = (let t = x + 1 in t * t) in a + 1`), and `let` nested with `यदि...तर्हि...अन्यथा` lower cleanly with exact values.
3. **Hygiene & zero variable capture:**
   - Outer parameter shadowing: `f(x) = let x = x + 1 in x * 2` lowers so `f(5) == 12` (not infinite self-reference or `10`).
   - Capture avoidance: `g(x) = let a = x + 1 in let x = 100 in a + x` lowers so `g(5) == 106` (NOT `201`, proving `a` captures outer `x`, never inner `x`!).
   - Shadowing chain: `let x = 10 in let y = x + 1 in let x = 20 in x + y` evaluates to `31`.

### P4 — Bilingual `Deva == IAST` Byte-For-Byte Lowering Parity & Cross-Engine Equivalence
1. Identical multi-line programs written in Devanagari vs IAST using `उपयोगः`/`upayogaḥ`, `कार्यम्`/`kāryam`, `स्थापय...अन्तः`/`sthāpaya...antaḥ`, nested `यदि...तर्हि...अन्यथा`/`yadi...tarhi...anyathā`, `विभज्य`/`vibhajya`, `शेषः`/`śeṣaḥ`, `अनन्तरम्`/`anantaram`, `पृच्छ`/`pṛccha`, and all 13 Sanskrit builtin aliases (`सम्पूर्णम्`/`sampūrṇam`→`whole`, `अनुपातः`/`anupātaḥ`→`ratio`, `कुलम्`/`kulam`→`total`, `धारणम्`/`dhāraṇam`→`holding`, `अनुदिशम्`/`anudiśam`→`along`, `अत्र`/`atra`→`here`, `शून्यम्`/`śūnyam`→`zero`, `उन्नयनम्`/`unnayanam`→`lift`, `दैर्घ्यम्`/`dairghyam`→`length`, `भाजकाः`/`bhājakāḥ`→`divisors`, `चिह्नम्`/`cihnam`→`sign`, `न्यूनतमम्`/`nyūnatamam`→`min`, `अधिकतमम्`/`adhikatamam`→`max`) produce **100% byte-for-byte identical** lowered canonical `.hny` (`hsd_desugar(deva) == hsd_desugar(iast)` and identical SHA-256).
2. `यदि cond तर्हि a अन्यथा b` lowers to `[b, a] at [(cond) != 0]`, returning `a` for `cond = 1`, `cond = 5`, `cond = -3` and `b` for `cond = 0`, including when `a` and `b` are 2-element lists.
3. `hsd_extract_imports(src)` extracts exact ordered module names identically across `उपयोगः "mod"`, `upayogaḥ "mod"`, and `use "mod"`.
4. Lowered canonical `.hny` programs execute with **100% bit-exact identical output** under BOTH stock `~/bin/hny run --orders 12 --values` AND bare-metal `out/hsc_compile.elf` (including auto-polyfilled `min`/`max`!).

### P5 — Human-Grade Bilingual `file:line:col` Diagnostics (`hsd_diagnose`) & Planted Faults
1. Clean valid programs (both canonical Honey V1 and multi-line bilingual Sanskrit) produce `err_count == 0`, `warn_count == 0`, and `शुद्धम्/OK [<file>]: 0 errors, 0 warnings`.
2. Every planted fault triggers its exact bilingual `दोषः/ERROR [file:line:col]` or `सावधानता/WARN [file:line:col]` diagnostic with exact 1-based `line`, `col`, raw source excerpt, and caret `^`:
   - `E001` (`HSD_DIAG_UNCLOSED_STR`): unterminated `"..."` string literal at exact opening quote `line:col`.
   - `E002` (`HSD_DIAG_UNMATCHED_OPEN`): unclosed `(` or `[` at exact opening `line:col`.
   - `E003` (`HSD_DIAG_UNMATCHED_CLOSE`): unexpected `)`/`]` or mismatched `(]` at exact closing `line:col` naming the opener.
   - `E004` (`HSD_DIAG_BAD_IF`): malformed `यदि x > 0`, `यदि x > 0 तर्हि 1`, `यदि x > 0 तर्हि 1 अन्यथा`, stray `तर्हि` / `अन्यथा`.
   - `E005` (`HSD_DIAG_BAD_LET`): malformed `स्थापय x = 1` / `let x = 1` (missing `अन्तः`/`in`), missing `=`, missing body after `in`, stray `अन्तः`.
   - `E006` (`HSD_DIAG_DUP_DEF`): duplicate top-level definition naming BOTH first line number and redefined line number.
   - `E007` (`HSD_DIAG_UNLAB_UNTIL`): unlabelled `until(...)` stepping violation at exact `line:col` of `until` (while `-- choice` preceding or inline tagged `until(...)` produces `0` errors!).
   - `W008` (`HSD_DIAG_DIVMOD_PREC`): warning on unparenthesized `a - b div 2` / `a + b mod 2` (while `a - (b div 2)` and `(a - b) div 2` produce `0` warnings!).
   - `W009` (`HSD_DIAG_UNARY_NEG`): warning on leading unary `-1` in `[-1, 0]` / `f(1, -2)` (while `[0 - 1, 0]` produces `0` warnings!).

### P6 — Bare-Metal `/tmp/hsc_p1_desugar.elf` & HoneySpeak Integration Suites
1. `C1 + C14 + C16 + progs/hsc_desugar_cli.hny` compiles cleanly via `/home/kingchipo/AGDEV/honeyspeakc/out/hsc_compile.elf` (strict `allow_until=0`!) into `/tmp/hsc_p1_desugar.elf` in `< 500 ms` and runs `--desugar`, `--diag`, `--check-syntax`, `--imports`, `--fold` in `< 20 ms`.
2. `/tmp/hsc_p1_desugar.elf --desugar` produces 100% SHA-256 identical canonical `.hny` for Devanagari vs IAST programs, and both `~/bin/hny --orders 12 --values` and `out/hsc_compile.elf` evaluate that lowered `.hny` with 100% identical stdout.
3. `tests/t28_c16_desugar_diag.hny` passes `hsc_gate.sh --standalone --extra src/hsc_ir.hny --extra src/hsc_ast_parser.hny --extra src/hsc_desugar.hny --orders 12 --assert-pass` (`0 walls`, `0 choices`, all `*_PASS` = `1`).
4. `/home/kingchipo/AGDEV/honeyspeak/examples/23_bilingual_sanskrit_native.hny` passes `/tmp/hsc_p1_desugar.elf --check-syntax`, lowers cleanly, and its lowered output passes BOTH `honeyspeak_gate.sh --orders 12 --stepping --fast --assert-all` AND `out/hsc_compile.elf` with 100% identical output.
5. `/home/kingchipo/AGDEV/honeyspeak/fuzz/r48_v220_desugar_bilingual.hny` passes `honeyspeak_gate.sh --orders 12 --stepping --fast --assert-all` directly (`ADMITTED`).
