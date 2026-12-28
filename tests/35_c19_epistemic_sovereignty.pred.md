# Test 31 Pre-Run Prediction Sheet — HoneySpeakC Layer C19 Epistemic & Semantic Sovereignty Engine (`src/hsc_epistemic_engine.hny` & `progs/hsc_check_cli.hny`)

**Sealed and SHA-256 hashed BEFORE creating or running `src/hsc_epistemic_engine.hny`, `progs/hsc_check_cli.hny`, and `tests/t31_c19_epistemic_sovereignty.hny`.**

---

## 1. Architectural Contract (`C19`, prefix `hsq_` / `HSQ_`)
- 100% Pure HoneySpeak / Honey V1 (ZERO Rust, ZERO C, ZERO C++, ZERO Python, ZERO JavaScript, ZERO LLVM/Cranelift).
- Layer `C19` (`src/hsc_epistemic_engine.hny`) depends **ONLY** on Layer `C1` (`src/hsc_ir.hny`) and Layer `C14` (`src/hsc_ast_parser.hny`), with **0** symbol collisions across all 15 `honeyspeakc` libraries, all 46 `honeyspeak` unified libraries, and all `HoneySwarm` libraries.
- Pure library contract: ZERO top-level `ask`, `flow on`, `state`, `crystal`, `number`, `know`, `plant`, or `file`.
- Every unavoidable variable-length `until()` loop carries an explicit `-- choice <sym>: <why>` annotation on its preceding line, passing `./audit_stepping.sh --strict --c7-check` with `unlabelled_until=0 status=CLEAN` AND compiling cleanly under strict `out/hsc_compile.elf ... 0`.
- Epistemic Integrity (Law L1): 6 disjoint standings (`1=decided`, `2=a choice`, `3=a wall`, `4=learned`, `5=new`, `6=silent`); `hsq_standing_can_promote(src, dst)` returns `1` iff `src == dst` and `1 <= src <= 6` (`learned` NEVER promotes to `decided`).
- Bare-metal CLI (`progs/hsc_check_cli.hny`, prefix `hsqcli_`) compiles directly from `C1 + C14 + C19 + progs/hsc_check_cli.hny` via `out/hsc_compile.elf` into `/tmp/hsc_p4_check.elf` supporting `--orders N`, `--check-know`, `--check-crystal`, `--quasicrystal`, `--primes`, and `--standing`.

---

## 2. Falsifiable Pre-Run Predictions (`tests/t31_c19_epistemic_sovereignty.hny`)

1. **`T31_STANDING_ABI_PASS` (6-Standing Epistemic Integrity):**
   - Exact canonical names: `1 -> "decided"`, `2 -> "a choice"`, `3 -> "a wall"`, `4 -> "learned"`, `5 -> "new"`, `6 -> "silent"`, out-of-range (`0`, `7`) -> `""` (`hsq_standing_ok == 0`).
   - Strict non-promotion: `hsq_standing_can_promote(4, 1) == 0` (`learned` NEVER promotes to `decided`), `hsq_standing_can_promote(2, 1) == 0`, `hsq_standing_can_promote(3, 1) == 0`, `hsq_standing_can_promote(1, 1) == 1`.
   - Deduced partition: `hsq_standing_is_deduced(1..3) == 1`, `hsq_standing_is_deduced(4..6) == 0`.

2. **`T31_QUASICRYSTAL_PARITY_PASS` (100% Exact Parity with `~/bin/hny`):**
   - `hsq_square(2)`: `standing=DECIDED`, `n=4`, `rank=2`, `index=5`, `rotations=[1, 2, 4]` (count `3`), bit-exact with `~/bin/hny` `rank(square(2))` & `rotations(square(2))`.
   - `hsq_five(2)`: `standing=DECIDED`, `n=5`, `rank=4`, `index=31`, `rotations=[1, 2, 5, 10]` (count `4`), bit-exact with `~/bin/hny`.
   - `hsq_hexagonal(2)`: `standing=DECIDED`, `n=3`, `rank=2`, `index=7`, `rotations=[1, 2, 3, 6]` (count `4`), bit-exact with `~/bin/hny`.
   - `hsq_eight(2)`: `standing=DECIDED`, `n=8`, `rank=4`, `index=17`, `rotations=[1, 2, 4, 8]` (count `4`), bit-exact with `~/bin/hny`.
   - `hsq_ten(2)`: `standing=DECIDED`, `n=10`, `rank=4`, `index=11`, `rotations=[1, 2, 5, 10]` (count `4`), bit-exact with `~/bin/hny`.
   - `hsq_twelve(2)`: `standing=DECIDED`, `n=12`, `rank=4`, `index=13`, `rotations=[1, 2, 3, 4, 6, 12]` (count `6`), `has_choice=1` (`HE-LDG-07`), bit-exact with `~/bin/hny`.
   - General `hsq_block(n, c)` parity: `block(7, 2) -> (rank=6, idx=127, rots=[1,2,7,14])`; `block(9, 2) -> (rank=6, idx=73, rots=[1,2,3,6,9,18])`; `block(15, 2) -> (rank=8, idx=151, rots=[1,2,3,5,6,10,15,30])`; `square(3) -> idx=5`; `hexagonal(4) -> idx=7`; `eight(3) -> idx=41`; `ten(4) -> idx=41`; `block(18, 2) -> idx=19`.
   - Planted Wall cases (`HE-TWO-01`): `square(1)`, `square(0)`, `square(-1)`, `hexagonal(-2)`, `block(6, 2)`, `block(2, 2)` ALL return `HSQ_ST_WALL` (`standing == 3`, `hsq_block_ok == 0`).
   - Bilingual Sanskrit dispatcher `hsq_block_by_name`: Devanagari == IAST == English for all 6 blocks (`चतुरस्र`/`caturasra`/`square` .. `द्वादशकोण`/`dvādaśakoṇa`/`twelve`).

3. **`T31_PRIMES_TURN_PARITY_PASS` (Exact 64-Bit Primality, Factorization, Turn/Order & `whole_trace`):**
   - Deterministic primality `hsq_is_prime`: exact on small cases (`0,1,4,9,15 -> 0`; `2,3,5,7,97,997 -> 1`), Carmichael numbers (`561, 1105, 1729, 2465, 2821, 6601 -> 0`!), large 32-bit/64-bit primes (`1000000007, 1000000009, 2147483647, 1000000000039, 9007199254740881 -> 1`) and semiprimes (`1000000007 * 1000000009 -> 0`!).
   - `hsq_primes_upto(30)` has length `10` (`[2, 3, 5, 7, 11, 13, 17, 19, 23, 29]`, sum `129`); `hsq_prime_count_upto(100) == 25`.
   - `hsq_prime_factors(360)` -> `[2, 2, 2, 3, 3, 5]` (length `6`, product `360`); `hsq_prime_factors(997)` -> `[997]`; `hsq_prime_factors(1)` -> empty (`length 0`).
   - `hsq_turn_order(a, b)` matches `~/bin/hny` `order(turn a/b)` 100%: `1/4 -> 4`, `2/6 -> 3`, `3/12 -> 4`, `0/5 -> 1`, `5/7 -> 7`, `1/1 -> 1`, `7/4 -> 4`, `1/12 -> 12`.
   - `hsq_whole_trace(a, b)` matches `~/bin/hny` `whole_trace(turn a/b)` 100%: `order in {1, 2, 3, 4, 6} -> 1`, `order in {5, 7, 8, 12} -> 0`.

4. **`T31_KNOW_CRT_SOLVER_PASS` (Exact Multi-Premise CRT, Choices, Next-Reading & Planted Walls):**
   - Consistent coprime system (`x = 2 mod 3`, `x = 3 mod 5`, `x = 2 mod 7`): `M = 105, R = 23`; `ask x mod 15 -> DECIDED (8)`; `ask x mod 105 -> DECIDED (23)`; `ask x mod 30 -> CHOICE (2 options [8, 23], next_reading = 2)`.
   - Consistent non-coprime system (`z = 1 mod 4`, `z = 3 mod 6`): `M = 12, R = 9`; `ask z mod 12 -> DECIDED (9)`; `ask z mod 24 -> CHOICE (2 options [9, 21], next_reading = 8)`; `ask z -> CHOICE (9 mod 12)`.
   - Arbitrary-precision BigInt CRT (> 64-bit reach across 3 large primes `1000003, 1000033, 1000037`): exact reconstruction `R mod M == target`.
   - **Planted Fault (Conflicting `know` Wall):** `y = 1 mod 4` and `y = 2 mod 6` -> `standing == HSQ_ST_WALL (3)`, exact witness `[4, 1, 6, 2, 2]` (`gcd(4, 6) = 2`, `(1 - 2) mod 2 = 1 != 0`); 3-premise system with hidden pair conflict (`m=3,r=1`, `m=4,r=1`, `m=6,r=2`) returns exact conflicting pair witness `[4, 1, 6, 2, 2]`.
   - Declarative source parser `hsq_eval_know_src`: parses real multi-line `number`/`know`/`ask` text and matches every standing, residue, option count, next reading, and wall witness identically under reversed premise order!

5. **`T31_CRYSTAL_WALLS_PASS` (Exact Ring Order, Crystal Planting Solver & Wall Detector):**
   - Ring engine orders `hsq_order_at` match `~/bin/hny` `order(B, m, x)` 100%:
     - `square(2)`: `stage 3 -> [0,0]=1, [1,0]=4`; `stage 7 -> [1,0]=8`; `stage 8 -> [1,0]=2, [4,0]=1`; `stage 6 -> [1,0]=4, [2,0]=4, [3,0]=1`; `stage 9 -> [1,0]=12`; `stage 11 -> [1,0]=3`.
     - `hexagonal(2)`: `stage 2 -> [1,0]=3`; `stage 3 -> [1,0]=3`; `stage 4 -> [1,0]=6, [2,0]=3`; `stage 5 -> [1,0]=2`; `stage 6 -> [1,0]=3`; `stage 11 -> [1,0]=4`.
   - Crystal standings & wholes match `~/bin/hny` 100%:
     - `square(2) size 3 stage 3`: empty -> `CHOICE (8 wholes)`; `[0,0]=+1` -> `CHOICE (4 wholes)`; `[1,0]=+0` -> `CHOICE (2 wholes)`; `[0,0]=+1, [1,0]=+0` -> `DECIDED (1 whole, 0 walls)`.
     - `square(2) size 3 stage 8`: empty -> `CHOICE (4 wholes)`; `[0,0]=+1` -> `CHOICE (2 wholes)`; `[1,0]=+0` -> `DECIDED (1 whole, 0 walls)`.
     - `square(2) size 3 stage 6`: `[1,0]=+1, [0,1]=+1` -> `DECIDED (1 whole, 0 walls)`.
   - **Planted Faults (Crystal Walls):**
     - `stage 5` on `square(2)` (`gcd(5, 5) == 5 != 1`) -> `HSQ_ST_WALL`.
     - Out-of-bounds `[2, 0]` on `size 3` -> `HSQ_ST_WALL`.
     - Opposite signs `[0,0]=+1` and `[0,0]=-1` on `stage 3` -> `HSQ_ST_WALL`, `bridges == 0`.
     - Turn conflict `[1,0]=+0` and `[0,1]=+2` on `stage 3` -> `HSQ_ST_WALL`, `d == 2`, `g == 4`, `bridges == 1`, `wall_cells > 0`.
     - Turn conflict `[1,0]=+1` and `[0,1]=+2` on `stage 6` -> `HSQ_ST_WALL`, `d == 3`, `g == 4`, `bridges == 1`, `wall_cells > 0`.

6. **`T31_ORDERS_VERIFIER_PASS` (Native `--orders 12` Shuffled Verifier + Planted Order/Stepping/Wall Faults):**
   - Valid multi-function functional program (`f(x) = x * x + 1`, `g(a, b) = f(a) + f(b)`, `ask g(3, 4)`) passes `hsq_verify_orders(src, 12, 0, 1)` with `admitted == 1`, `standing == HSQ_ST_DECIDED`, `orders_checked == 12`, `walls == 0`, `choices == 0`, identical canonical AST fingerprint across all 12 shuffles!
   - Valid declarative `know` program (`number x`, `know x = 2 mod 3`, `know x = 3 mod 5`, `ask x mod 15`) passes `hsq_verify_orders(src, 12, 0, 1)` with `admitted == 1`, `orders_checked == 12`, `walls == 0`, `choices == 0`.
   - Valid annotated `-- choice` `until()` program passes `hsq_verify_orders(src, 12, 0, 1)` with `admitted == 1` (annotation glued to its definition across all 12 shuffles!).
   - **Planted Faults Refused (`admitted == 0`):**
     1. Duplicate/shadowed definition (`f(x) = x + 1` and `f(x) = x + 2`) -> `REFUSED`, `err == HSA_ERR_DUP_FN (3)`, `standing == HSQ_ST_WALL`.
     2. Conflicting `know` premises (`know y = 1 mod 4`, `know y = 2 mod 6`, `ask y mod 12`) -> `REFUSED`, `walls >= 1`, `standing == HSQ_ST_WALL`.
     3. Unlabelled `until()` (`bad(x) = until(step(x), done)`) -> `REFUSED`, `err == HSA_ERR_STEPPING (2)`, `standing == HSQ_ST_WALL`.
     4. Open choice under `--assert-pass` (`number x`, `know x = 2 mod 3`, `ask x mod 6`) -> `REFUSED` when `assert_pass == 1` (`choices == 1`, `standing == HSQ_ST_CHOICE`), `ADMITTED` when `assert_pass == 0`.
     5. Syntax error (`bad(x = 1 + )`) -> `REFUSED`, `err == HSA_ERR_SYNTAX (1)`, `standing == HSQ_ST_WALL`.

7. **Gates & Bare-Metal Execution Verification:**
   - `./audit_stepping.sh --strict --c7-check src/hsc_epistemic_engine.hny progs/hsc_check_cli.hny` -> `unlabelled_until=0 status=CLEAN`.
   - `./hsc_gate.sh tests/t31_c19_epistemic_sovereignty.hny --standalone --extra src/hsc_ir.hny --extra src/hsc_ast_parser.hny --extra src/hsc_epistemic_engine.hny --orders 12 --assert-pass` -> `ADMITTED (0 walls, 0 choices)`.
   - `out/hsc_compile.elf` compiles `C1 + C14 + C19 + progs/hsc_check_cli.hny` -> `/tmp/hsc_p4_check.elf`, executing live `--orders 12`, `--check-know`, `--check-crystal`, `--quasicrystal`, `--primes`, `--standing` with 100% verdict parity against `~/bin/hny --orders 12`.
   - `0` symbol collisions across all 15 `honeyspeakc` libs + all 46 `honeyspeak` unified libs.
