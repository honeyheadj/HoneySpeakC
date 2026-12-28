# Prediction Sheet 27 — HoneySpeakC v0.9.0 49-Routine Runtime Parity (`read/2`, `length(int)`, `gcd`, `lcm`), Native Unmodified C13/C3/C6/C7 Compilation & Self-Hosted Native Graphify Builder (`progs/graphify.hny`)

- **Date (UTC):** 2026-12-28
- **Target Files:**
  - `src/hsc_ast_parser.hny` (`C14 v0.9.0`, adds `HSA_V9_VERSION = "v0.9.0"`)
  - `src/hsc_native_x86.hny` (`C15 v0.9.0`, 49-routine `HNY64` runtime: `HE-NLM-02` `length(non_neg_int)` in `#43`, `#47 read(text, base)`, `#48 gcd(a, b)`, `#49 lcm(a, b)`, `HSB_V9_VERSION = "v0.9.0"`, `HSB_LB_RT9_MAX = 49`, `length(HSB_R9_OFFS) == 50`, preserving all earlier version constants and offset tables)
  - `progs/hsc_compiler.hny` (`v0.9.0` 49-routine self-hosting native compiler, 100% 1-to-1 parity with `src/hsc_native_x86.hny` -> `out/hsc_compile.elf`)
  - `tests/t23_v090_gcd_witness.hny` (`t23_` prefix, `0` `until()`)
  - `tests/verify_bootstrap.sh` (updated for `v0.9.0` seed/checks + `gcd`/`lcm` + native witness + native graphify)
  - `out/hsc_witness.elf` (compiled from unmodified `C1 + C7 + C13` via `out/hsc_compile.elf`)
  - `progs/graphify.hny` -> `out/hsc_graphify.elf` (fourth self-hosted native compiler tool, `0` unlabelled `until()`)
- **Hard Constraint:** 100% Pure HoneySpeak / Honey V1 (`0` Rust, `0` C/C++, `0` LLVM/GCC/Assembler/Linker, `0` Python, `0` JavaScript). Every unavoidable `until()` annotated (`-- choice <sym>:`), Law L1 `--orders 12 --assert-pass` (`0 walls`, `0 choices`), `0` symbol collisions across all 15 HSC + 46 HS + 30 HSW libs + `swarm134.hny`.

## Falsifiable Pre-Run Predictions

### Deliverable 1 — HoneySpeakC v0.9.0 49-Routine `HNY64` Runtime Parity (`C14+C15` & `progs/hsc_compiler.hny`)
1. **Version & Table Backward Compatibility:**
   - `HSA_VERSION == "v0.5.0"`, `HSA_V6_VERSION == "v0.6.0"`, `HSA_V7_VERSION == "v0.7.0"`, `HSA_V8_VERSION == "v0.8.0"`, `HSA_V9_VERSION == "v0.9.0"`.
   - `HSB_VERSION == "v0.5.0"`, `HSB_V6_VERSION == "v0.6.0"`, `HSB_V7_VERSION == "v0.7.0"`, `HSB_V8_VERSION == "v0.8.0"`, `HSB_V9_VERSION == "v0.9.0"`.
   - `HSB_LB_RT_MAX == 27` (`length(HSB_R6_OFFS) == 28`), `HSB_LB_RT7_MAX == 44` (`length(HSB_R7_OFFS) == 45`), `HSB_LB_RT8_MAX == 46` (`length(HSB_R8_OFFS) == 47`), `HSB_LB_RT9_MAX == 49` (`length(HSB_R9_OFFS) == 50`).
   - `src/hsc_ast_parser.hny`, `src/hsc_native_x86.hny`, and ALL test suites `t18..t23` pass `./hsc_gate.sh` (`ADMITTED`, `--orders 12 --assert-pass`, `0 walls`, `0 choices`) both standalone and `--libs 15`.
   - `0` symbol collisions internally across 15 HSC libs and externally across all 46 HS + 30 HSW libs + `swarm134.hny`.
2. **Exact Semantics of `#43 length(non_neg_int)`, `#47 read(text, base)`, `#48 gcd(a, b)`, `#49 lcm(a, b)` (both `src/hsc_native_x86.hny` and `progs/hsc_compiler.hny`):**
   - `length(0) == 0`, `length(255) == 1`, `length(256) == 2`, `length(65536) == 3`; `length(-1)` exits with Honey wall code `3`.
   - `read("12345", 10) == 12345`, `read("-42", 10) == -42`, `read("ff", 16) == 255`, `read("FF", 16) == 255`, `read("0", 10) == 0`; `read("bad", 10)`, `read("", 10)`, `read("-", 10)`, `read("8", 8)` exit with Honey wall code `3`.
   - `gcd(0, 0) == 0`, `gcd(0, 7) == 7`, `gcd(7, 0) == 7`, `gcd(48, 18) == 6`, `gcd(-48, 18) == 6`, `gcd(48, -18) == 6`, `gcd(-48, -18) == 6`. Non-Tag-0 args (`gcd("a", 2)`, `gcd(2, [1])`, `gcd(ratio(1, 2), 3)`) exit with wall code `3`.
   - `lcm(0, 0) == 0`, `lcm(0, 7) == 0`, `lcm(7, 0) == 0`, `lcm(12, 18) == 36`, `lcm(-12, 18) == 36`, `lcm(12, -18) == 36`, `lcm(-12, -18) == 36`, overflow-safe `lcm(1000000000000, 1000000000000) == 1000000000000`, `lcm(100000000000, 150000000000) == 300000000000` (via `(|a| / gcd(|a|, |b|)) * |b|`). Non-Tag-0 args (`lcm("a", 2)`, `lcm(2, [1])`, `lcm(ratio(1, 2), 3)`) exit with wall code `3`.
   - Compile-time planted faults: wrong arity (`gcd(5)`, `gcd(1, 2, 3)`, `lcm(5)`, `lcm(1, 2, 3)`, `read("1")`, `read("1", 10, 1, 1)`) refused cleanly (`HSB_ERR_UNDEF_FN` in C15 / `COMPILE_ERR 6` in `out/hsc_compile.elf`), corrupted ELF rejected by `hsb_verify_native_elf`.
3. **True 3-Stage Self-Hosting v0.9.0 Bootstrap Fixed Point:**
   - `S0 (/tmp/hsc_v080_seed.elf) -> S1 -> S2 -> S3` succeeds cleanly with `audit_stepping.sh --strict --c7-check progs/hsc_compiler.hny` -> `status=CLEAN`.
   - `SHA-256(out/hsc_compile_s2.elf) == SHA-256(out/hsc_compile_s3.elf)` (100% bit-exact fixed point, installed to `out/hsc_compile.elf`, valid `ELF64 X86-64` at `0x400078`).

### Deliverable 2 — Unmodified `C13` Native Witness Compiler (`out/hsc_witness.elf`) + `C3`/`C6`/`C7` Native Compilation
4. **Unmodified `C1 + C7 + C13` Native Witness Compiler (`out/hsc_witness.elf`):**
   - Tree-shaken via `out/hsc_treeshake.elf` and compiled cleanly via `out/hsc_compile.elf` (with `allow_until=1`) from unmodified `src/hsc_ir.hny` + `src/hsc_parser.hny` + `src/hsc_witness_compiler.hny`.
   - Supports BOTH direct string `out/hsc_witness.elf "<hsk_witness_str>"` (1 arg) AND file mode `out/hsc_witness.elf --file <path.hsk>` (2 args), outputting `bytes(hsx_compile_bundle(src))`.
   - 100% SHA-256 byte-for-byte identical to `~/bin/hny` across ALL 26 bilingual witness pairs (`52` witnesses covering all canonical families, `Deva == IAST`, `.hsk` file round-trip, AND `6` planted faults producing identical `ok=0` refusal bundles), with large ms speedup over `~/bin/hny`.
5. **Unmodified `C3`, `C6`, `C7` Native Compilation:**
   - `C3` (`hsj_emit_hny` across kinds 1, 2, 3, 4), `C6` (`hsn_emit_verilog` + `hsn_emit_gate_summary`), and `C7` (`hsp_parse_ir` + `hsp_classify_rule`, including unlabelled `until()` rejection) all compile natively via `out/hsc_compile.elf` and produce 100% byte-exact output matching `~/bin/hny`.

### Deliverable 3 — Fourth Self-Hosted Native Tool: Unified Graphify Builder (`progs/graphify.hny` -> `out/hsc_graphify.elf`)
6. **Pure-HoneySpeak Native Unified Graphify Builder:**
   - `audit_stepping.sh --strict --c7-check progs/graphify.hny` outputs `unlabelled_until=0 c7_verified=1 status=CLEAN`.
   - Compiles cleanly via `out/hsc_compile.elf` into `out/hsc_graphify.elf` in milliseconds.
   - CLI `out/hsc_graphify.elf <manifest_files.tsv> <commit_sha> <out_graph.json>` writes schema-exact Graphify v1 `graph.json` directly via `write_file` and prints `GRAPHIFY_NATIVE_OK: files=<F> nodes=<N> edges=<E> defs=<D> asks=<A>`.
   - Output validates cleanly with `jq -e .`, matches `build_graphify.sh`'s exact counts (`files`, `nodes`, `edges`, `defs`, `asks`) and schema across all 244+ ecosystem files (`honeyspeak + honeyspeakc + HoneySwarm`), matches canonical `jq -c .` SHA-256, and executes in `< 500 ms` (massive speedup over AWK+jq's `~8,500 ms`).
   - Planted fault: synthetic manifest containing a file with a Honey def calling another def + an `ask` + a bash function produces exact expected node/edge/def/ask counts and rejects malformed self-loops (`src == dst`) and duplicate edges.
