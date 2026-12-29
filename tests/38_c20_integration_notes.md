# HoneySpeakC Layer C20 (`src/hsc_epistemic_native.hny`) — Phase-2 Coordinator Integration Notes

- **Layer:** `C20` (`src/hsc_epistemic_native.hny`, `v1.5.0`, `सङ्ख्यायन्त्रम्` / `saṅkhyāyantram`, `HSQN_CMD_ID = 21`)
- **Strict Prefix:** `hsqn_` / `HSQN_` (`555` defs, `0` internal dupes, `0` collisions across all `19` HoneySpeakC + `46` HoneySpeak + `HoneySwarm` libs = `21,427` total symbols)
- **Strict Dependencies:** ONLY `C1` (`src/hsc_ir.hny`), `C5` (`src/hsc_silicon.hny`), and `C14` (`src/hsc_ast_parser.hny`) — ZERO dependency on `C15`, `C18`, or `C19`.
- **Stepping Cleanliness:** `15` `until()` calls, `15/15` explicitly tagged with `-- choice`, `0` unlabelled `until()` (`audit_stepping.sh --strict --c7-check` = `CLEAN`).
- **Position Independence:** `hsqn_emit_rt_block(base_off, alloc_off, wall_off)` has **ZERO external relocations**; it depends ONLY on `HSB_R6_OFF_ALLOC` (`alloc_off`) and `HSB_R6_OFF_WALL` (`wall_off`).

---

## 1. Unified C20 Runtime Block Layout (`6,693` bytes total)

`hsqn_emit_rt_block(base_off, alloc_off, wall_off)` emits a single self-contained, position-independent `6,693`-byte machine-code block containing all 10 routines (`#86..#95`), shared leaf arithmetic/ring-order helpers (`gcd`, 128-bit `powmod`, `egcd`, `ramified_prime`, `euler_phi`, `modpos`, `local_order`), and the 12-byte deterministic Miller-Rabin base table `[2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37]`.

| Routine ID | Symbol | Offset from `base_off` | ABI / Calling Convention | Wall Behavior |
|---:|---|---:|---|---|
| `#86` | `__hny_is_prime` | `+0` | 1-arg `rax = Tag-0 n` -> `rax = Tag-0 (0\|4)` | `exit 3` if non-Tag-0 (`n <= 1` returns `0`) |
| `#87` | `__hny_primes` | `+311` | 1-arg `rax = Tag-0 limit` -> `rax = Tag-1 List` | `exit 3` if non-Tag-0, `< 0`, or `> 100000` |
| `#88` | `__hny_factors` | `+605` | 1-arg `rax = Tag-0 n` -> `rax = Tag-1 List` | `exit 3` if non-Tag-0 or `n <= 0` (`1 -> []`) |
| `#89` | `__hny_mod_order` | `+1018` | 2-arg `rax = a, rcx = m` -> `rax = Tag-0 ord` | `exit 3` if non-Tag-0, `m < 2`, or `gcd(a,m) != 1` |
| `#90` | `__hny_block_mk` | `+1277` | 2-arg `rax = n, rcx = c` -> `rax = Tag-3 kind=9` | `exit 3` on `n not in 3..120`, `\|c\| < 2`, `HE-TWO-01` (`index <= 1`), or i62 overflow |
| `#91` | `__hny_block_rank` | `+2425` | 1-arg `rax = blk` -> `rax = Tag-0 rank` | `exit 3` if not `Tag-3 kind=9` |
| `#92` | `__hny_block_index` | `+2462` | 1-arg `rax = blk` -> `rax = Tag-0 index` | `exit 3` if not `Tag-3 kind=9` |
| `#93` | `__hny_block_rotations` | `+2499` | 1-arg `rax = blk` -> `rax = Tag-1 List` | `exit 3` if not `Tag-3 kind=9` |
| `#94` | `__hny_know_solve` | `+2675` | 2-arg `rax = pairs, rcx = q` -> `rax = Tag-1 List` | Returns `[1, val, 1]`, `[2, R, M]`, or `[3, g, m1, r1, m2, r2]`; `exit 3` on bad types/`q<1`/`m<1` |
| `#95` | `__hny_crystal_check` | `+3471` | 4-arg stack `[rbp+16..40] = blk, sz, st, plants` | Returns `[1, 0]` (`decided`) or `[3, reason]` (`1=blk, 2=size, 3=stage, 4=ramified, 5=plant/oob, 6=conflict`) |

### Backward-Compatible `Tag-3 kind=9` Heap Layout (56 bytes)
```text
[ptr +  0] = 9           (kind = 9, identical to C15 HSB_R11_BLOCK_MK)
[ptr +  8] = blk_id      (0=square(n=4), 1=hexagonal(n=3), 2=five(n=5), 3=eight(n=8), 4=ten(n=10), 5=twelve(n=12), else n)
[ptr + 16] = c_raw       (signed raw i64 seed c)
[ptr + 24] = n_raw       (raw u64 cyclotomic order n in 3..120)
[ptr + 32] = rank_raw    (exact euler_phi(n))
[ptr + 40] = index_raw   (exact |Phi_n(c)| / gcd(|Phi_n(c)|, ramified_prime(n)))
[ptr + 48] = rot_raw     (exact lcm(2, n))
```
Because `square(c)` writes `blk_id = 0` at `[ptr + 8]` and `hexagonal(c)` writes `blk_id = 1` at `[ptr + 8]`, **existing `C15` `HSB_R11_HOLDING3` works 100% unchanged**!

> **Important Honey V1 Fact (Empirically Verified vs `~/bin/hny --values`):**
> `hexagonal(c)` IS `block(3, c)` (`n = 3`, `Phi_3(c) = c^2 + c + 1`, `index(hexagonal(2)) = 7`, `hexagonal(-2)` walls under `HE-TWO-01`), whereas `block(6, 2)` WALLS under `HE-TWO-01` (`Phi_6(2) = 3`, `3 / gcd(3, 3) = 1 <= 1`) and `block(6, 3)` has `index = 7`, `rank = 2`, `rotations = [1, 2, 3, 6]`. Therefore `hexagonal(c)` MUST dispatch `ord_n = 3` (NOT `6`) to `#90 __hny_block_mk`!

---

## 2. Exact Drop-In Patch Guide

### Step A — `libs.list`
Place `src/hsc_epistemic_native.hny` **immediately before `src/hsc_native_x86.hny`** (after `src/hsc_ast_parser.hny`; note `C18` `src/hsc_runtime_talk.hny` should also precede `C15` if loaded via `libs.list` order):
```text
src/hsc_ast_parser.hny
src/hsc_epistemic_native.hny
src/hsc_native_x86.hny
```

### Step B — `src/hsc_native_x86.hny` (4 localized edits)

#### B.1 Routine Label IDs (right after `HSB_LB_RT14_MAX = 85`, line ~121)
```hny
HSB_LB_IS_PRIME        = 86
HSB_LB_PRIMES          = 87
HSB_LB_FACTORS         = 88
HSB_LB_MOD_ORDER       = 89
HSB_LB_BLOCK_MK_C20    = 90
HSB_LB_BLOCK_RANK      = 91
HSB_LB_BLOCK_INDEX     = 92
HSB_LB_BLOCK_ROTATIONS = 93
HSB_LB_KNOW_SOLVE      = 94
HSB_LB_CRYSTAL_CHECK   = 95
HSB_LB_RT15_MAX        = 95
```
*(Keep `#68 HSB_LB_BLOCK_MK` intact so historical offset tables `HSB_R11_OFFS..HSB_R14_OFFS` stay 100% invariant!)*

#### B.2 Embed `HSB_R15_BLK_EPIST` & `HSB_R15_OFFS` (right after `HSB_R14_BLK_ARENA`, line ~2910)
```hny
-- 86..95. C20 v1.5.0 Bare-Metal Quasicrystal, Number-Theory & Epistemic Routines (`#86..#95`)
HSB_R15_OFF_BASE            = HSB_R14_OFF_TALK_FRAME + hsi_len(hsr_emit_talk_frame)
HSB_R15_BLK_EPIST           = hsqn_emit_rt_block(HSB_R15_OFF_BASE, HSB_R6_OFF_ALLOC, HSB_R6_OFF_WALL)
HSB_R15_EPIST_OFFS          = hsqn_rt_offs(HSB_R15_OFF_BASE, HSB_R6_OFF_ALLOC, HSB_R6_OFF_WALL)
HSB_R15_OFF_IS_PRIME        = HSB_R15_EPIST_OFFS at [0]
HSB_R15_OFF_PRIMES          = HSB_R15_EPIST_OFFS at [1]
HSB_R15_OFF_FACTORS         = HSB_R15_EPIST_OFFS at [2]
HSB_R15_OFF_MOD_ORDER       = HSB_R15_EPIST_OFFS at [3]
HSB_R15_OFF_BLOCK_MK_C20    = HSB_R15_EPIST_OFFS at [4]
HSB_R15_OFF_BLOCK_RANK      = HSB_R15_EPIST_OFFS at [5]
HSB_R15_OFF_BLOCK_INDEX     = HSB_R15_EPIST_OFFS at [6]
HSB_R15_OFF_BLOCK_ROTATIONS = HSB_R15_EPIST_OFFS at [7]
HSB_R15_OFF_KNOW_SOLVE      = HSB_R15_EPIST_OFFS at [8]
HSB_R15_OFF_CRYSTAL_CHECK   = HSB_R15_EPIST_OFFS at [9]
```
Then update:
1. `HSB_R9_OFF_GCD = HSB_R15_OFF_BASE + hsi_len(HSB_R15_BLK_EPIST)`
2. In `HSB_R9_BLK_G` (line ~2982): replace `hsi_cat(HSB_R13_BLK_NT, HSB_R14_BLK_ARENA)` with `hsi_cat3(HSB_R13_BLK_NT, HSB_R14_BLK_ARENA, HSB_R15_BLK_EPIST)`.
3. Add `HSB_R15_OFFS` (append the 10 `HSB_R15_OFF_*` values to `HSB_R14_OFFS`, length `96`) and update `hsb_find_lbl_t` (line ~3013):
   ```hny
   hsb_find_lbl_t(ltbl, rtb, lid) = [hsb_find_lbl_list(hsa_ht64_get(ltbl, lid mod 64), lid), [1, rtb + (HSB_R15_OFFS at [hsi_cl(lid, HSB_LB_RT15_MAX)])]] at [(lid >= 1) * (lid <= HSB_LB_RT15_MAX)]
   ```

#### B.3 Intrinsic Dispatch (`hsb_intr_id`, `hsb_call_dispatch`, `hsb_emit_block_mk_cb`, lines ~3210–3290)
1. Upgrade `hsb_emit_block_mk_cb(cb, ord_n)` to pass `(n = ord_n << 2, c = rax)` to `#90 HSB_LB_BLOCK_MK_C20`:
   ```hny
   hsb_emit_block_mk_cb(cb, ord_n) = hsb_cb_fix(hsb_cb_lit(cb, hsi_cat(hss_x86_mov_r64_r64(1, 0), hsb_x86_mov_r32_imm(0, ord_n * 4))), HSB_PFX_CALL, HSB_LB_BLOCK_MK_C20)
   ```
   Update existing slots 39 & 40 in `hsb_call_dispatch`:
   - slot 39 (`square(c)`): `[hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_BLOCK_MK, 4), ...]`
   - slot 40 (`hexagonal(c)`): `[hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_BLOCK_MK, 3), ...]`
2. Append 14 new intrinsic IDs (`53..66`) to `hsb_intr_id(nm, ac)`:
   - `53`: `(nm == "five") * (ac == 1)` -> `HSB_WK_BLOCK_MK, 5`
   - `54`: `(nm == "eight") * (ac == 1)` -> `HSB_WK_BLOCK_MK, 8`
   - `55`: `(nm == "ten") * (ac == 1)` -> `HSB_WK_BLOCK_MK, 10`
   - `56`: `(nm == "twelve") * (ac == 1)` -> `HSB_WK_BLOCK_MK, 12`
   - `57`: `(nm == "block") * (ac == 2)` -> `hsb_call_2arg_rt(wk, hsa_top(args), hsa_top(hsa_pop(args)), HSB_LB_BLOCK_MK_C20)`
   - `58`: `(nm == "rank") * (ac == 1)` -> `hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_CALL_RT, HSB_LB_BLOCK_RANK)`
   - `59`: `(nm == "index") * (ac == 1)` -> `hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_CALL_RT, HSB_LB_BLOCK_INDEX)`
   - `60`: `(nm == "rotations") * (ac == 1)` -> `hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_CALL_RT, HSB_LB_BLOCK_ROTATIONS)`
   - `61`: `(nm == "is_prime") * (ac == 1)` -> `hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_CALL_RT, HSB_LB_IS_PRIME)`
   - `62`: `(nm == "primes") * (ac == 1)` -> `hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_CALL_RT, HSB_LB_PRIMES)`
   - `63`: `(nm == "factors") * (ac == 1)` -> `hsb_call_1arg_wk(wk, hsa_top(args), HSB_WK_CALL_RT, HSB_LB_FACTORS)`
   - `64`: `(nm == "mod_order") * (ac == 2)` -> `hsb_call_2arg_rt(wk, hsa_top(args), hsa_top(hsa_pop(args)), HSB_LB_MOD_ORDER)`
   - `65`: `(nm == "know_solve") * (ac == 2)` -> `hsb_call_2arg_rt(wk, hsa_top(args), hsa_top(hsa_pop(args)), HSB_LB_KNOW_SOLVE)`
   - `66`: `(nm == "crystal_check") * (ac == 4)` -> `hsb_call_stk(wk, cb, ll, nlb, strs, pctx, ftab, args, HSB_LB_CRYSTAL_CHECK, 4)`

#### B.4 Declarative `number`/`know`/`crystal`/`plant` Auto-Lowering in `hsb_compile_src_ex` (line ~3337)
```hny
hsb_compile_src_ex(src, aa)  = hsb_compile_program(hsa_parse_program_ex(hsqn_lower_decl(src), aa))
```
Because `hsqn_lower_decl` short-circuits immediately when `hsqn_has_decl(src) == 0`, there is zero rewrite cost on non-declarative programs, while ANY declarative Honey V1 epistemic program compiles straight to a bare-metal x86-64 ELF!

### Step C — `honeyspeakc.sh`
In both `cmd_build_compiler` (lines ~647–658) and `cmd_compile` (lines ~925–931 & `HSC_COMPILE_ENGINE=hny` bundle):
- Add `require_lib "$ROOT/src/hsc_epistemic_native.hny"`
- Include `"$ROOT/src/hsc_epistemic_native.hny"` right before `"$ROOT/src/hsc_native_x86.hny"` in the compiler source bundle.
- Note: also remove the duplicate `require_lib "$ROOT/src/hsc_runtime_talk.hny"` line observed at lines 651 and 929 while adding `hsc_epistemic_native.hny`.
- Re-run `./honeyspeakc.sh build-compiler --verify` to verify `S0 -> S1 -> S2 == S3` SHA-256 self-hosting fixed point with all 95 routines (`#1..#95`)!
