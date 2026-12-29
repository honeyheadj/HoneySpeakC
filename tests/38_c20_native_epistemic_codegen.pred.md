# Pre-Run Prediction Sheet 38: HoneySpeakC Layer C20 (`सङ्ख्यायन्त्रम्` / `saṅkhyāyantram`) — Bare-Metal Linux x86-64 Native Quasicrystal, Number-Theory, and Epistemic (`know` CRT / `crystal`) Codegen (`#86..#95`)

- **Date:** 2026-12-28
- **Repository:** `/home/kingchipo/AGDEV/honeyspeakc/`
- **Target Layer:** `C20` (`src/hsc_epistemic_native.hny`, `v1.5.0`), depending ONLY on `C1 + C5 + C14` (`src/hsc_ir.hny`, `src/hsc_silicon.hny`, `src/hsc_ast_parser.hny`) so Coordinator can place it cleanly right before `C15` (`src/hsc_native_x86.hny`) in `libs.list`.
- **Test Suite:** `tests/t34_c20_native_epistemic_codegen.hny` (strict `t34_` / `T34_` prefix)
- **Integration Guide:** `tests/38_c20_integration_notes.md`
- **Hard Laws:** 100% Pure HoneySpeak + POSIX Bash (0 Rust, 0 C, 0 C++, 0 LLVM, 0 Python, 0 JS); Law L1 `--orders 12 --assert-pass`; 0 unlabelled `until()`; 0 symbol collisions across all 19 `honeyspeakc` libs + all 46 `honeyspeak` libs + `HoneySwarm`.

## Empirically Verified `~/bin/hny --values` Contracts (Probed Pre-Implementation)

1. **Quasicrystal Block Constructors & Cyclotomic Index Law (`HE-TWO-01`):**
   - `square(c) == block(4, c)`: `rank=2`, `rotations=[1, 2, 4]`, `Phi_4(c) = c^2 + 1`, ramified prime `2`; `index`: `c=2 -> 5`, `c=3 -> 5`, `c=4 -> 17`, `c=5 -> 13`, `c=-2 -> 5`, `c=100000 -> 10000000001`.
   - `hexagonal(c) == block(3, c)`: `rank=2`, `rotations=[1, 2, 3, 6]`, `Phi_3(c) = c^2 + c + 1`, ramified prime `3`; `index`: `c=2 -> 7`, `c=3 -> 13`, `c=4 -> 7`, `c=5 -> 31`, `c=-3 -> 7`; `c=-2 -> WALL (HE-TWO-01)` because `Phi_3(-2) = 3` and `3 / gcd(3, 3) = 1 <= 1`.
   - `five(c) == block(5, c)`: `rank=4`, `rotations=[1, 2, 5, 10]`, `Phi_5(c) = c^4 + c^3 + c^2 + c + 1`, ramified prime `5`; `index`: `c=2 -> 31`, `c=3 -> 121`, `c=4 -> 341`, `c=5 -> 781`, `c=6 -> 311`, `c=-2 -> 11`.
   - `eight(c) == block(8, c)`: `rank=4`, `rotations=[1, 2, 4, 8]`, `Phi_8(c) = c^4 + 1`, ramified prime `2`; `index`: `c=2 -> 17`, `c=3 -> 41`, `c=4 -> 257`, `c=5 -> 313`, `c=-2 -> 17`.
   - `ten(c) == block(10, c)`: `rank=4`, `rotations=[1, 2, 5, 10]`, `Phi_10(c) = c^4 - c^3 + c^2 - c + 1`, ramified prime `5`; `index`: `c=2 -> 11`, `c=3 -> 61`, `c=4 -> 41`, `c=5 -> 521`, `c=-2 -> 31`.
   - `twelve(c) == block(12, c)`: `rank=4`, `rotations=[1, 2, 3, 4, 6, 12]`, `Phi_12(c) = c^4 - c^2 + 1`, ramified prime `1`; `index`: `c=2 -> 13`, `c=3 -> 73`, `c=4 -> 241`, `c=5 -> 601`, `c=6 -> 1261`, `c=100 -> 99990001`.
   - General `block(n, c)` (`3 <= n <= 120`, `|c| >= 2`): `block(6, 2) -> WALL (HE-TWO-01)`, `block(6, 3) -> rank=2, index=7, rotations=[1, 2, 3, 6]`, `block(6, 4) -> 13`, `block(6, 5) -> 7`, `block(6, -2) -> 7`, `block(7, 2) -> rank=6, index=127, rotations=[1, 2, 7, 14]`, `block(9, 2) -> rank=6, index=73, rotations=[1, 2, 3, 6, 9, 18]`, `block(15, 2) -> rank=8, index=151, rotations=[1, 2, 3, 5, 6, 10, 15, 30]`, `block(20, 2) -> index=205`.
   - Walls (`exit 3`): `n < 3`, `n > 120`, `|c| < 2` (`c in {-1, 0, 1}`), `index <= 1` (`HE-TWO-01`, incl. `block(6, 2)` and `hexagonal(-2)`), or signed 62-bit Tag-0 overflow.
   - Backward-compatible `Tag-3 kind=9` heap layout (56 bytes): `[9, blk_id, c_raw, n_raw, rank_raw, index_raw, rot_order_raw]`, where `blk_id = 0` for `square` (`n=4`), `1` for `hexagonal` (`n=3`), `2` for `five` (`n=5`), `3` for `eight` (`n=8`), `4` for `ten` (`n=10`), `5` for `twelve` (`n=12`), `n` otherwise — 100% compatible with `C15` `HSB_R11_HOLDING3`!

2. **Exact `~/bin/hny` Crystal & `know` Parity:**
   - `know`: `[[3, 2], [5, 3]]` mod `15` -> `[1, 8, 1]` (`decided`); mod `30` -> `[2, 8, 15]` (`a choice`); `[[4, 1], [6, 2]]` mod `12` -> `[3, 2, 4, 1, 6, 2]` (`a wall` with exact conflict witness).
   - `crystal`: `size` odd `1..769` (`reason 2`), `stage >= 2` (`reason 3`), `gcd(stage, index(blk)) == 1` (`reason 4`: `square(2)` `stage=5` walls; `hexagonal(2)` `stage=7` walls), bounds `|x|,|y| <= size/2` (`reason 5`), exact ring-order planting consistency & even-stage sign coupling (`reason 6`: `square(2) stage=3` has local order `4`, so `[1,0]=1, [0,1]=5` is `[1, 0]` decided while `[1,0]=1, [0,1]=2` is `[3, 6]` wall; `square(2) stage=2` with `[1,0]=1, [0,1]=-1` is `[3, 6]` wall while `[1,0]=1, [0,1]=1` is `[1, 0]` decided; `hexagonal(2) stage=5` has local order `2`, so `[1,0]=0, [0,1]=2` is `[1, 0]` while `[1,0]=0, [0,1]=1` is `[3, 6]`).

3. **Number Theory Exact Oracles:**
   - `is_prime`: `1` on `2, 3, 37, 41, 998244353, 1000000007, 2305843009213693951` ($2^{61}-1$); `0` on `-5, 0, 1, 4, 561, 1105, 1729, 41041, 341550071728321`.
   - `primes(50) == [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47]` (length 15), `length(primes(1000)) == 168`.
   - `factors(1) == []`, `factors(12) == [2, 2, 3]`, `factors(360) == [2, 2, 2, 3, 3, 5]`, `factors(561) == [3, 11, 17]`, `factors(1000000007) == [1000000007]`, `factors(2305843009213693951) == [2305843009213693951]`.
   - `mod_order(2, 7) == 3`, `mod_order(3, 7) == 6`, `mod_order(2, 15) == 4`, `mod_order(1, 13) == 1`, `mod_order(2, 1000000007) == 500000003`.

## Falsifiable Predictions (Sealed BEFORE Writing `src/hsc_epistemic_native.hny` or `tests/t34_c20_native_epistemic_codegen.hny`)

### P1 — Layer C20 Metadata, Routine IDs `#86..#95`, ABI Constants & Runtime Block Integrity
1. `HSQN_VERSION == "v1.5.0"`, `hsqn_is_cmd("सङ्ख्यायन्त्रम्") == 1`, `hsqn_is_cmd("saṅkhyāyantram") == 1`, `hsqn_is_cmd("other") == 0`.
2. Routine IDs match exact Phase-2 C15 slot table: `HSQN_LB_IS_PRIME == 86`, `HSQN_LB_PRIMES == 87`, `HSQN_LB_FACTORS == 88`, `HSQN_LB_MOD_ORDER == 89`, `HSQN_LB_BLOCK_MK == 90`, `HSQN_LB_BLOCK_RANK == 91`, `HSQN_LB_BLOCK_INDEX == 92`, `HSQN_LB_BLOCK_ROTATIONS == 93`, `HSQN_LB_KNOW_SOLVE == 94`, `HSQN_LB_CRYSTAL_CHECK == 95`, `HSQN_LB_RT15_MAX == 95`.
3. `hsqn_verify_rt_block == 1`: unified runtime block `hsqn_emit_rt_block(1000, 0, 128)` has length `> 1,500` bytes, all 10 offsets in `hsqn_rt_offs(1000, 0, 128)` are strictly increasing starting at `1000`, and `hsqn_rt_block_total_len` matches `hsi_len(hsqn_emit_rt_block(1000, 0, 128))` exactly.
4. `T34_META_RT_PASS == 1`.

### P2 — Pure-HoneySpeak Declarative `number`/`know`/`crystal`/`plant` Lowerer (`hsqn_lower_decl`)
1. `hsqn_has_decl` returns `1` on declarative `number`/`know`/`crystal`/`plant` sources and `0` on plain expression/function sources.
2. Lowering a declarative `number x / know x = 2 mod 3 / know x = 3 mod 5 / ask x mod 15 / ask x mod 30` program emits canonical `ask know_solve([[3, 2], [5, 3]], 15)` and `ask know_solve([[3, 2], [5, 3]], 30)` that parses cleanly under `C14` `hsa_parse_program` (`hsa_prog_ok == 1`, `hsa_prog_err == 0`).
3. Lowering a declarative `crystal c on square(2) size 5 stage 3 / plant c at [1, 0] = 1 / plant c at [0, 1] = -1 / ask walls(c)` program emits canonical `ask crystal_check(square(2), 5, 3, [[1, 0, 1], [0, 1, 0 - 1]])` (zero bare unary negative literals inside lists!) that parses cleanly under `C14` `hsa_parse_program` (`hsa_prog_ok == 1`).
4. **Order-independence:** placing `ask x mod 15` *before* `know x = 3 mod 5` / `know x = 2 mod 3` / `number x` lowers to a valid `ask know_solve(...)` collecting ALL premises for `x`.
5. **Idempotence & pass-through:** regular functions and non-declarative `ask` lines pass through unchanged, and `hsqn_lower_decl(hsqn_lower_decl(s)) == hsqn_lower_decl(s)`.
6. `T34_DECL_LOWER_PASS == 1`.

### P3 — Standalone Live x86-64 CPU Selftest & Wall ELF Emitters (`hsqn_emit_selftest_elf`)
1. `hsqn_emit_selftest_elf(0)` emits a valid Linux x86-64 `ELF-64` executable (`hsqn_verify_selftest_elf == 1`, `hss_verify_elf64(..., HSS_EM_X86_64) == 1`, size `> 2,500 B`).
2. All 10 wall ELFs `hsqn_emit_selftest_elf(1..10)` pass `hsqn_verify_selftest_elf == 1`.
3. `T34_ELF_EMIT_PASS == 1`.

### P4 — Planted Faults & Negative Verifier Checks
1. Corrupting ELF magic byte 0, corrupting `e_machine` byte 18, or truncating `hsqn_emit_selftest_elf(0)` to 100 bytes causes `hsqn_verify_selftest_elf == 0`.
2. Non-declarative source (`f(x) = x + 1\nask f(5)`) produces `hsqn_has_decl == 0` and passes through `hsqn_lower_decl` verbatim.
3. Invalid `mode = 99` to `hsqn_emit_selftest_elf(99)` returns `HSI_EMPTY` (`hsqn_verify_selftest_elf == 0`).
4. `T34_PLANTED_FAULTS_PASS == 1`.

### P5 — Live Bare-Metal x86-64 CPU Execution Parity vs `~/bin/hny --values` & Disassembly
1. Live execution of `/tmp/hsc_p2c_selftest.elf` (`mode = 0`) exits `0` and prints exact parity results matching `~/bin/hny --values` and mathematical oracles across ALL 10 routines `#86..#95`:
   - 16/16 `is_prime` cases (including 5 Carmichael numbers + `2305843009213693951`)
   - 5/5 `primes` cases (`0, 1, 2, 50` exact list + `len(primes(1000)) == 168`)
   - 6/6 `factors` cases (`1, 12, 360, 561, 1000000007, 2305843009213693951`)
   - 5/5 `mod_order` cases (`(2,7)=3, (3,7)=6, (2,15)=4, (1,13)=1, (2,1000000007)=500000003`)
   - 30+/30+ quasicrystal `rank`/`index`/`rotations` checks across ALL 6 named blocks (`square`, `hexagonal`, `five`, `eight`, `ten`, `twelve`) at `c in {2, 3, 4, 5, -2/-3, 100/100000}` PLUS general `block(6,3..5)`, `block(7,2)`, `block(9,2)`, `block(15,2)`, `block(20,2)`
   - 5/5 `know_solve` cases (`decided`, `a choice`, `a wall` conflict witness, 3-clock CRT, negative residues)
   - 14/14 `crystal_check` cases (valid, congruent, conflict, ramified `stage=5`/`stage=7`/`stage=31`, even size, invalid stage, out-of-bounds, even-stage sign coupling, hexagonal, five-fold)
2. ALL 10 planted wall ELFs (`mode = 1..10`: `block(6,2)`, `hexagonal(-2)`, `square(1)`, `block(2,2)`, `block(121,2)`, `mod_order(6,9)`, `mod_order(2,1)`, `factors(0)`, `primes(-1)`, `rank(42)`) exit with **exact exit status `3`** (Honey epistemic WALL!).
3. `objdump -D -b binary -m i386:x86-64 -M intel --start-address=120 /tmp/hsc_p2c_selftest.elf` disassembles cleanly with zero `(bad)` instructions in the code section.
4. Law L1 gate (`./hsc_gate.sh ... --orders 12 --assert-pass`) passes on BOTH `src/hsc_epistemic_native.hny` (`--pure-lib` on `C1+C5+C14`) AND `tests/t34_c20_native_epistemic_codegen.hny`; `./audit_stepping.sh --strict --c7-check` reports `CLEAN` (`0` unlabelled `until()`); `0` symbol collisions across all 19 HSC + 46 HS + HoneySwarm libs.
