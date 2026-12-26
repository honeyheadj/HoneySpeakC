# Pre-Run Prediction Sheet — Test 15: HoneySpeakC Layer C13 Upgrade (25 Canonical Families + Track 1 Raised Ceilings)

**Target Library:** `/home/kingchipo/AGDEV/honeyspeakc/src/hsc_witness_compiler.hny` (`HSX_VERSION = "v0.4.0"`, 25 canonical families)  
**Target Test:** `/home/kingchipo/AGDEV/honeyspeakc/tests/t15_witness_compiler_v041.hny`  
**Sealed BEFORE Execution:** SHA-256 recorded in `tests/15_witness_compiler_v041.pred.sha256` prior to creating and running `t15_witness_compiler_v041.hny`.

---

## 1. Section 1 — Library Metadata, 25-Family Registry & Raised Ceilings (Track 1 Sync)

- Constants & registry size:
  - `HSX_FAM_TWELVE_DISC == 21`, `HSX_FAM_JOIN_NOGO == 22`, `HSX_FAM_CLOSURE_ORBIT12 == 23`, `HSX_FAM_SELECTOR_RAY == 24`, `HSX_FAM_EM_TORUS == 25`.
  - `length(HSX_FAM_DEVA) == 26`, `length(HSX_FAM_IAST) == 26`, `hsp_contains(hsx_summary, "\"families\":25") == 1`.
  - Standalone `C1 + C7 + C13` independence preserved (`0` dependencies on C2..C6, C8..C12), `unlabelled_until=0` (`status=CLEAN`).
- Exact `nsa_sounds` phonetic parity (`Deva == IAST` bit-exact) for all 5 new family names:
  - Fam 21: `द्वादशभेदः` == `dvādaśabhedaḥ` (`24558351956386451369961140320`)
  - Fam 22: `सन्धिबाधा` == `sandhibādhā` (`1719028851019013509169`)
  - Fam 23: `द्वादशभ्रमणम्` == `dvādaśabhramaṇam` (`412020775376318074115744289604251734`)
  - Fam 24: `मानकिरणः` == `mānakiraṇaḥ` (`104200514107060008839295072`)
  - Fam 25: `द्विघातवलयः` == `dvighātavalayaḥ` (`1609456446378254937184293998768224`)
- Raised Track 1 ceilings in Families 13, 17, 18:
  - Family 13 (`विद्युत्दुर्बलम्`/`vidyutdurbalam`): accepts `ew_m = 65..256` (`m=65, 128, 256` compile bit-exact Deva==IAST, `step_clean == 1`, `0` `until`, emitting `ew_m <= 256`); rejects `m=257`.
  - Family 17 (`क्षेत्रसन्धिः`/`kṣetrasandhiḥ`): accepts `ea_m = 33..128` (`(33, 3)`, `(64, 5)`, `(128, 12)` proofs AND `(128, 0)` refutation compile bit-exact Deva==IAST, `0` `until`, emitting `ea_m <= 128`); rejects `m=129`.
  - Family 18 (`चक्रन्यूनम्`/`cakranyūnam`): accepts `dw_p <= 97` with `((dw_p <= 19) + (dw_k <= 2)) > 0` (`(19, 3)`, `(23, 2)`, `(97, 2)`, `(97, 1)` proofs AND `(25, 2)`, `(49, 2)`, `(91, 2)` composite refutations compile bit-exact Deva==IAST, `0` `until`, using `dw_m20` 20-bit squaring and `{2, 3, 5, 7}` divisor checks); rejects `(23, 3)`, `(97, 3)`, `(98, 2)`.

---

## 2. Section 2 — All 5 New Canonical Families (21..25): `Deva == IAST` Bit-Exact Compilation & Zero-`until`

For EVERY valid proof AND Law ZT-3 counterexample across Families 21..25:
1. Both Devanagari and IAST parse to the exact same 10-element AST.
2. Both round-trip identically under `hsx_render_deva` and `hsx_render_iast`.
3. Both compile via `hsx_compile_witness` to **byte-for-byte identical** `.hny` (`rd at [3] == ri at [3]`), with `step_clean == 1` AND **`hsp_has_until == 0`** (STRICT ZERO `until`!), carrying all 3 provenance headers and exact verdict tags:
   - Fam 21 (`द्वादशभेदः`/`dvādaśabhedaḥ`): `pol=1` `[1]`, `[7]`, `[256]` -> `HSW_TWELVE_DISC_PASS`; `pol=2` `[0]` -> `FA_TWELVE_DISC_K0_CEX_PASS`.
   - Fam 22 (`सन्धिबाधा`/`sandhibādhā`): `pol=1` `[4, 12]`, `[6, 12]`, `[2, 4]`, `[5, 10]` -> `HSW_JOIN_LINK_PASS`; `pol=2` `[4, 6]`, `[8, 12]`, `[2, 15]`, `[5, 6]`, `[2, 12]`, `[6, 6]` -> `FA_JOIN_NOGO_CEX_PASS`.
   - Fam 23 (`द्वादशभ्रमणम्`/`dvādaśabhramaṇam`): `pol=1` `[10, 16]`, `[10, 19]`, `[7, 13]` -> `HSW_CLOSURE_ORBIT12_PASS`; `pol=2` `[10, 11]`, `[2, 10]` -> `FA_CLOSURE_COPRIME_CEX_PASS`.
   - Fam 24 (`मानकिरणः`/`mānakiraṇaḥ`): `pol=1` `[3]`, `[4]`, `[6]` -> `HSW_SELECTOR_RAY_PASS`; `pol=2` `[2]` -> `FA_SELECTOR_M1_CEX_PASS`; `pol=2` `[5]`, `[7]`, `[120]` -> `FA_SELECTOR_NONCRYST_CEX_PASS`.
   - Fam 25 (`द्विघातवलयः`/`dvighātavalayaḥ`): `pol=1` `[1, 0]`, `[7, 0]`, `[12, 0]` -> `HSW_EM_TORUS_PASS`; `pol=2` `[0, 0]` -> `FA_EM_TORUS_N0_CEX_PASS`; `pol=1` `[3, 1]` -> `HSW_EM_LIFT_N3_PASS`; `pol=2` `[0, 1]`, `[2, 1]`, `[4, 1]`, `[7, 1]`, `[12, 1]` -> `FA_EM_LIFT_NOGO_CEX_PASS`.

---

## 3. Section 3 — Strict Planted-Fault & Law ZT-2 Rejection Firewall (Families 13, 17, 18, 21..25)

ALL malformed / out-of-bounds / invalid-polarity statements MUST return `ok == 0` at parse/compile time:
- Ceiling violations: `विद्युत्दुर्बलम् 257`, `क्षेत्रसन्धिः 129 3`, `चक्रन्यूनम् 23 3`, `चक्रन्यूनम् 97 3`, `चक्रन्यूनम् 98 2`.
- Fam 21: proof `k=0`, proof `k=257`, refutation `k=1`, arity 2.
- Fam 22: `r=1`, `s=121`, arity 1.
- Fam 23: `b1=1`, `b2=501`, arity 1.
- Fam 24: proof `ord=2`, proof `ord=5`, refutation `ord=3`, refutation `ord=4`, refutation `ord=6`, `ord=1`, `ord=121`.
- Fam 25: proof `(0, 0)`, proof `(7, 1)`, refutation `(7, 0)`, refutation `(3, 1)`, `mode=2`, `n=13`.
- AND live `honeyspeakc.sh compile-witness --verify` MUST ADMIT all valid proofs & refutations across Families 21..25 + lifted ceilings (`Deva == IAST` SHA-256 identical) AND MUST REFUSE semantically false witnesses (`प्रमेयम् सन्धिबाधा 4 6 सिद्धम् ।`, `खण्डनम् सन्धिबाधा 4 12 विरोधः ।`, `प्रमेयम् द्वादशभ्रमणम् 10 11 सिद्धम् ।`, `खण्डनम् द्वादशभ्रमणम् 10 16 विरोधः ।`, `प्रमेयम् चक्रन्यूनम् 91 2 सिद्धम् ।`) at `--orders 12 --assert-pass`!
