# Prediction Sheet 22 — Self-Hosted Pure-HoneySpeak Native Tree-Shaker (`progs/treeshaker.hny` -> `out/hsc_treeshake.elf`)

- **Date (UTC):** 2026-12-28
- **Target Files:** `progs/treeshaker.hny` (100% pure HoneySpeak), compiled by `C14+C15 v0.6.0` into `out/hsc_treeshake.elf`, wired into `honeyspeakc.sh treeshake` & `honeyspeakc.sh build-treeshaker`.
- **Hard Constraint:** Zero Rust, zero C/C++, zero LLVM, zero Python, zero JS; the tree-shaker algorithm itself is written entirely in pure HoneySpeak (`.hny`), compiled by HoneySpeakC's own pure-HoneySpeak compiler (`C14+C15`) into a standalone native Linux x86-64 ELF-64 binary.

## Falsifiable Pre-Run Predictions

1. **Exact Functional Parity with Reference AWK Tree-Shaker:**
   - Given `(bundle_path, entry_expr, out_path, stats_path)` via CLI `arg_str(1..4)`, `out/hsc_treeshake.elf`:
     - Parses all `supply "..."` directives (deduplicated in encounter order).
     - Preserves `-- choice <sym>:` and `-- no jump <sym>:` annotations for every reachable definition.
     - Drops existing top-level `ask ...` lines and extracts every top-level `name = rhs` / `name(p1, ...) = rhs` definition into a 65,536-slot open-addressing hash table (`O(1)` lookup).
     - Seeds BFS reachability from identifiers in `entry_expr` (stripping `--` comments and `"..."` string literals), excludes local parameter names shadowed on each definition's LHS, and traverses transitive dependencies.
     - Emits preserved `supply` lines, reachable definitions (with their `-- choice`/`-- no jump` comments) in exact original file order, and `ask <entry_expr>`, writing `<in_defs> <out_defs>` to `stats_path`.
   - Output SHA-256 on ALL test bundles — including:
     1. 15-layer `honeyspeakc` bundle (`~400 KiB`, `1,961+` defs)
     2. 46-layer `honeyspeak` bundle (`~500 KiB`, `5,962+` defs)
     3. Unified `149`-library ecosystem bundle (`~5.02 MiB`, `24,683+` defs)
     — matches `run_treeshake_awk` **100% byte-for-byte identical (SHA-256 equal)**!

2. **Native Hot-Path Performance:**
   - `out/hsc_treeshake.elf` tree-shakes the `~5.02 MiB` (`24,683` defs) unified bundle in `< 100 ms` (faster than or competitive with mawk/gawk) with zero AWK invoked in the hot path when `out/hsc_treeshake.elf` is present.

3. **Self-Host Fixed Point Preservation:**
   - Running `./honeyspeakc.sh self-host` with the native tree-shaker active still achieves `Stage1_SHA256 == Stage2_SHA256` and `RTL(Stage0) == RTL(Stage1) == RTL(Stage2)` with `0` failures.
   - `verify_all.sh 12` passes `0` failures end-to-end.
