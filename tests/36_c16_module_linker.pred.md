# Pre-Run Prediction Sheet 36: HoneySpeakC Layer C16 — Real Recursive `उपयोगः`/`upayogaḥ`/`use` Module Resolution & Linker

- **Date:** 2026-12-28
- **Repository:** `/home/kingchipo/AGDEV/honeyspeakc/` (Layer `C16`: `src/hsc_desugar.hny` + `progs/hsc_desugar_cli.hny` + `tests/t32_c16_module_linker.hny`)
- **Layer / Prefix:** `C16` (`hsd_` / `HSD_`, CLI driver `hsdc_` / `HSDC_`, Test `t32_` / `T32_`), depends ONLY on `C1` (`src/hsc_ir.hny`) + `C14` (`src/hsc_ast_parser.hny`); ZERO `read_file` inside `src/hsc_desugar.hny`.
- **Hard Laws:** 100% Pure HoneySpeak + POSIX Bash (0 Rust, 0 C, 0 C++, 0 LLVM, 0 Python, 0 JS); 100% backward compatibility with `tests/t28_c16_desugar_diag.hny`; Law L1 `--orders 12 --assert-pass` (standalone `C1+C14+C16` AND full `--libs 19`); `0` unlabelled `until()` (`audit_stepping.sh --strict --c7-check CLEAN`); `0` symbol collisions across all 19 `honeyspeakc` libs + 46 `honeyspeak` libs + `HoneySwarm`.

## Falsifiable Predictions (Sealed BEFORE Editing Code or Running `t32_c16_module_linker.hny` / `/tmp/hsc_p2a_desugar.elf`)

### P1 — Metadata, Backward Compatibility, New Error Codes, Zero Collisions & Zero Stepping Debt
1. `HSD_VERSION == "v0.1.0"` and `hsd_version == "v0.1.0"` remain intact (`t28_c16_desugar_diag.hny` passes 100% unchanged), alongside `HSD_V2_VERSION == "v0.2.0"` and `hsd_linker_version == "v0.2.0"`.
2. New bilingual linker error codes are defined distinctly alongside existing `E001–E007` and `W008–W009`:
   - `HSD_ERR_CYCLE == 10` (`E010`: circular module import)
   - `HSD_ERR_MOD_MISSING == 11` (`E011`: module not found)
   - `HSD_ERR_MOD_DUP == 12` (`E012`: duplicate top-level symbol across linked modules)
3. `src/hsc_desugar.hny` remains a 100% pure library with ZERO `read_file` / `write_file` / top-level `ask` calls, passing `hsc_gate.sh src/hsc_desugar.hny --standalone --extra src/hsc_ir.hny --extra src/hsc_ast_parser.hny --pure-lib --orders 12`.
4. `audit_stepping.sh --strict --c7-check src/hsc_desugar.hny progs/hsc_desugar_cli.hny tests/t32_c16_module_linker.hny` reports `unlabelled_until=0 c7_verified=1 status=CLEAN`.
5. Zero symbol collisions across all 19 HoneySpeakC libs + 46 HoneySpeak libs + HoneySwarm (`hsd_`/`HSD_`, `hsdc_`/`HSDC_`, `t32_`/`T32_`).

### P2 — Import Location Extractor (`hsd_extract_imports_loc`) & Pure Path Helpers (`hsd_dirname`, `hsd_has_ext_hny`, `hsd_norm_path`, `hsd_cand_paths`)
1. `hsd_extract_imports_loc(src)` returns an ordered cons-list of `[mod_name, line, col]` for every `उपयोगः "mod"` / `upayogaḥ "mod"` / `use "mod"`, with exact 1-based physical `line` and 1-based UTF-8 opening-quote `col` (e.g. `use "alpha"` on line 2 -> `["alpha", 2, 5]`; `उपयोगः "beta"` on line 3 -> `["beta", 3, 8]`; `upayogaḥ "gamma"` on line 4 -> `["gamma", 4, 10]`).
2. `hsd_dirname`:
   - `hsd_dirname("foo.hny") == "."`
   - `hsd_dirname("") == "."`
   - `hsd_dirname("/foo.hny") == "/"`
   - `hsd_dirname("a/b/c.hny") == "a/b"`
   - `hsd_dirname("/tmp/mods/main.hny") == "/tmp/mods"`
3. `hsd_has_ext_hny` (O(1), 0 `until()`):
   - `hsd_has_ext_hny("math.hny") == 1`, `hsd_has_ext_hny(".hny") == 1`
   - `hsd_has_ext_hny("math") == 0`, `hsd_has_ext_hny("hny") == 0`, `hsd_has_ext_hny("") == 0`, `hsd_has_ext_hny("math.HNY") == 0`
4. `hsd_norm_path` collapses `//`, `/./`, leading `./`, and `x/..` segments:
   - `hsd_norm_path("/tmp/mods/sub/../base.hny") == "/tmp/mods/base.hny"`
   - `hsd_norm_path("./base.hny") == "base.hny"`
   - `hsd_norm_path("/tmp//./a/b/../c.hny") == "/tmp/a/c.hny"`
5. `hsd_cand_paths(cur_dir, mod_name, lib_dirs)`:
   - Absolute `/abs/mod` (no `.hny`) -> `["/abs/mod.hny", "/abs/mod"]` (NEVER prepends `cur_dir` or `lib_dirs`).
   - Absolute `/abs/mod.hny` (with `.hny`) -> `["/abs/mod.hny"]` (NEVER appends `.hny.hny`).
   - Relative `"math"` with `cur_dir="/proj"` and `lib_dirs=["/lib1", "/lib2"]` -> ordered candidates `["/proj/math.hny", "/proj/math", "/lib1/math.hny", "/lib1/math", "/lib2/math.hny", "/lib2/math"]` (deduplicating if a `lib_dir == cur_dir`).
   - Relative `"math.hny"` with `cur_dir="/proj"` and `lib_dirs=["/lib1"]` -> `["/proj/math.hny", "/lib1/math.hny"]`.

### P3 — Pure In-Memory Recursive Topological Linker (`hsd_link_modules`)
1. **Linear chain (`main -> mid -> base`):** Dependencies are emitted in exact topological order (`base` before `mid` before `main`), producing valid single-line canonical Honey V1 parseable by `hsa_parse_program` (`hsa_prog_ok == 1`).
2. **Diamond deduplication (`A -> B, C`; `B -> D`; `C -> D`, including mixed `"D"` vs `"D.hny"`):** Module `D` is emitted **EXACTLY ONCE** before `B` and `C`, with ZERO duplicate definitions (`hsa_prog_ok == 1`, exact expected function count).
3. **Non-root `ask` stripping & root `ask` preservation:** Top-level `ask`/`पृच्छ`/`pṛccha` statements in imported modules are stripped cleanly, while ALL definitions + `ask` statements of the root module are preserved (`hsa_prog_nasks` equals ONLY the root's asks).
4. **Full C16 desugaring & single `min`/`max` polyfill across modules:** Multi-line defs, hygienic `स्थापय`/`let`, nested `यदि...तर्हि...अन्यथा`, and all 13 Sanskrit builtins lower cleanly inside every linked module; if both an imported module and root use `न्यूनतमम्`/`min`, the `min` polyfill is emitted **EXACTLY ONCE** at the top of the linked output (`hsa_prog_ok == 1`).
5. **Devanagari == IAST == English byte-for-byte identity:** Linking identical multi-module programs using `उपयोगः "math_mod"` vs `upayogaḥ "math_mod"` vs `use "math_mod"` produces **100% byte-for-byte identical** canonical `.hny` (`out_deva == out_iast == out_en`), independent of root filename.

### P4 — Planted Faults in Pure In-Memory Linker (`E010`, `E011`, `E012`)
1. **Direct self-cycle (`self -> self`)** -> returns `[0, "", diag, HSD_ERR_CYCLE]` (`err_code == 10`), `diag` contains `(E010)`, `self.hny:1:5`, bilingual Deva+English message, `self.hny -> self.hny`, source line, and caret `^`.
2. **Indirect 2-cycle (`a -> b -> a`) & 3-cycle (`main -> x -> y -> z -> x`)** -> returns `[0, "", diag, HSD_ERR_CYCLE]` (`err_code == 10`) with exact cycle chain (`a -> b -> a` / `x -> y -> z -> x`) and exact `file:line:col` of the cycle-closing import.
3. **Missing module (`main -> no_such_mod` and transitive `main -> b -> missing_leaf`)** -> returns `[0, "", diag, HSD_ERR_MOD_MISSING]` (`err_code == 11`) with exact `file:line:col` pointing into the importing module, module name, searched locations, and bilingual Deva+English message.
4. **Duplicate top-level symbol across two distinct modules (`main -> m1, m2` where both `m1` and `m2` define `dup_fn`)** -> returns `[0, "", diag, HSD_ERR_MOD_DUP]` (`err_code == 12`) naming `dup_fn`, first defining module & line, and second `file:line:col`.

### P5 — Law L1 `--orders 12` Gating & Regression Safety
1. `tests/t28_c16_desugar_diag.hny` passes `hsc_gate.sh` (`--standalone --extra src/hsc_ir.hny --extra src/hsc_ast_parser.hny --extra src/hsc_desugar.hny --orders 12 --assert-pass` AND `--libs 19 --orders 12 --assert-pass`).
2. `tests/t32_c16_module_linker.hny` passes `hsc_gate.sh` (`--standalone --extra src/hsc_ir.hny --extra src/hsc_ast_parser.hny --extra src/hsc_desugar.hny --orders 12 --assert-pass` AND `--libs 19 --orders 12 --assert-pass`) with `0 walls`, `0 choices`, all `T32_*_PASS == 1`.

### P6 — Bare-Metal `/tmp/hsc_p2a_desugar.elf` Live Filesystem Verification (`/tmp/hsc_p2a_mods/`)
1. `C1 + C14 + C16 + progs/hsc_desugar_cli.hny` compiles cleanly via `out/hsc_compile.elf` (strict `allow_until=0`, NO `--allow-until`!) to `/tmp/hsc_p2a_desugar.elf`.
2. **Diamond import on disk:** `main.hny` uses `b.hny` & `c.hny` (including subdirectory `sub/../base` canonical dedup), both use `base.hny` (with `ask` stripped from non-root modules!) -> `--resolve main.hny -o linked.hny` outputs `DESUGAR_OK <bytes>`, compiles cleanly via `out/hsc_compile.elf`, and executes **100% bit-exact** vs `~/bin/hny run --orders 12 --values`.
3. **Bilingual `Deva == IAST == English` on disk:** `deva.hny` (`उपयोगः`), `iast.hny` (`upayogaḥ`), and `en.hny` (`use`) produce **100% SHA-256 identical** resolved canonical `.hny` output.
4. **Real HoneySpeak unified library import:** A test file importing `use "native_compiler"` (resolved automatically via default `/home/kingchipo/AGDEV/honeyspeak/src/unified` or `--lib-dir`) resolves cleanly, compiles via `out/hsc_compile.elf`, and returns exact bit-exact values vs `~/bin/hny` (e.g. `nk_builtin_parity_all == 1`, `NK_LIBS_CNT == 46`).
5. **Planted circular import on disk (`cyc_a.hny -> cyc_b.hny -> cyc_a.hny`):** exits non-zero (exit `3`) with bilingual `दोषः/ERROR [...:line:col] (E010)` caret diagnostic.
6. **Planted missing module on disk (`use "no_such_mod_xyz"`):** exits non-zero (exit `3`) with bilingual `दोषः/ERROR [...:line:col] (E011)` caret diagnostic naming `no_such_mod_xyz` and all searched directories.
7. **Planted duplicate symbol across modules on disk:** exits non-zero (exit `3`) with bilingual `दोषः/ERROR [...:line:col] (E012)` caret diagnostic.
8. **Backward compatibility of `--desugar`, `--diag`, `--check-syntax`, `--imports`, `--fold`, `--version` + `--desugar --resolve` alias:** all work cleanly on `/tmp/hsc_p2a_desugar.elf`.
