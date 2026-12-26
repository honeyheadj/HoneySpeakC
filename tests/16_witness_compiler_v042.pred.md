# Pre-Run Prediction Sheet — Test 16: C13 Native HoneySpeak Witness Compiler v0.4.2 (32 Families: F1 Kinds 30–32 + F7 Kinds 33–36)

**Date (UTC):** 2026-12-26  
**Target Library:** `/home/kingchipo/AGDEV/honeyspeakc/src/hsc_witness_compiler.hny` (Layer `C13`, `साक्ष्यसंकलकः` / `sākṣyasaṃkalakaḥ`)  
**Target Test:** `/home/kingchipo/AGDEV/honeyspeakc/tests/t16_witness_compiler_v042.hny` (`--standalone --extra C1+C7+C13` AND `--libs 13`, `--orders 12 --assert-pass`)  
**Epistemic Laws:** `HE-1` / `HE-HGA-04` (`Deva == IAST` bit-exact), `HE-LGD-03`, `HE-F5-REV`, `HE-EMU-57`, `HE-TCL-01`, `HE-HOL-05`, `HE-ICO-07`, `HE-MAG-09/10`, `ZT-2`, `Law L1`.

---

## Sealed Pre-Run Predictions (Written & Hashed BEFORE Editing/Running `t16_witness_compiler_v042.hny`)

1. **P1 — 32-Family Registry Metadata (`Deva == IAST`):**
   - `HSX_FAM_SNF_OBSTRUCT == 26`, `HSX_FAM_KORSELT == 27`, `HSX_FAM_TOWER_LIFT == 28`, `HSX_FAM_GLUING_SEAM == 29`, `HSX_FAM_HOLONOMY_GAP == 30`, `HSX_FAM_ICOSAHEDRAL == 31`, `HSX_FAM_HARPER_HALL == 32`.
   - `length(HSX_FAM_DEVA) == 33` and `length(HSX_FAM_IAST) == 33`.
   - `hsx_summary` contains `"families":32`.
   - All 7 new Devanagari ↔ IAST pairs resolve to their exact family IDs (`26..32`):
     - `स्थानीयबाधा` == `sthānīyabādhā` == 26
     - `कपटमूलम्` == `kapaṭamūlam` == 27
     - `स्तम्भबाधा` == `stambhabādhā` == 28
     - `सन्धितलम्` == `sandhitalam` == 29
     - `भ्रमणान्तरम्` == `bhramaṇāntaram` == 30
     - `विंशतिफलकम्` == `viṃśatiphalakam` == 31
     - `चुम्बकबन्धः` == `cumbakabandhaḥ` == 32

2. **P2 — F1 Families 26..28 Bit-Exact Bilingual Compilation (ZERO `until()`):**
   - Family 26 (`स्थानीयबाधा` / `sthānīyabādhā`): `प्रमेयम् स्थानीयबाधा 1 3 15 45 सिद्धम् ।` (proof `HSW_SNF_OBSTRUCTION_PASS`) and `खण्डनम् स्थानीयबाधा 1 5 9 45 विरोधः ।` + `खण्डनम् स्थानीयबाधा 1 2 15 45 विरोधः ।` (refute `FA_SNF_OBSTRUCTION_CEX_PASS`).
   - Family 27 (`कपटमूलम्` / `kapaṭamūlam`): `प्रमेयम् कपटमूलम् 101 सिद्धम् ।` (proof `HSW_KORSELT_PRIME_PASS`) and `खण्डनम् कपटमूलम् 561 विरोधः ।` (refute `FA_KORSELT_CEX_PASS`).
   - Family 28 (`स्तम्भबाधा` / `stambhabādhā`): `प्रमेयम् स्तम्भबाधा 1 0 सिद्धम् ।`, `प्रमेयम् स्तम्भबाधा 4 1 सिद्धम् ।` (proof `HSW_TOWER_LIFT_PASS`), `खण्डनम् स्तम्भबाधा 4 0 विरोधः ।`, `खण्डनम् स्तम्भबाधा 1 1 विरोधः ।` (refute `FA_TOWER_LIFT_CEX_PASS`).
   - Every pair satisfies Deva == IAST AST equality, byte-identical `.hny` output, `hsp_is_step_clean(hny) == 1`, and `hsp_has_until(hny) == 0`.

3. **P3 — F7 Families 29..32 Bit-Exact Bilingual Compilation (ZERO `until()`, Native Honey V1 Primitives):**
   - Family 29 (`सन्धितलम्` / `sandhitalam`): `प्रमेयम् सन्धितलम् 3 6 12 सिद्धम् ।` (`HSW_GLUING_SEAM_PASS`), `खण्डनम् सन्धितलम् 4 6 12 विरोधः ।` (`FA_GLUING_SEAM_CEX_PASS`).
   - Family 30 (`भ्रमणान्तरम्` / `bhramaṇāntaram`): `प्रमेयम् भ्रमणान्तरम् 3 1 1 0 सिद्धम् ।` (`HSW_HOLONOMY_GAP_PASS`), `खण्डनम् भ्रमणान्तरम् 1 0 1 1 विरोधः ।` & `खण्डनम् भ्रमणान्तरम् 2 1 1 1 विरोधः ।` (`FA_HOLONOMY_GAP_CEX_PASS`).
   - Family 31 (`विंशतिफलकम्` / `viṃśatiphalakam`): `प्रमेयम् विंशतिफलकम् 2 1 1 2 सिद्धम् ।` (`HSW_ICOSAHEDRAL_CUT_PASS`), `खण्डनम् विंशतिफलकम् 2 1 0 2 विरोधः ।` (`FA_ICOSAHEDRAL_CUT_CEX_PASS`).
   - Family 32 (`चुम्बकबन्धः` / `cumbakabandhaḥ`): `प्रमेयम् चुम्बकबन्धः 3 8 1 सिद्धम् ।` (`HSW_HARPER_HALL_PASS`), `खण्डनम् चुम्बकबन्धः 3 8 4 विरोधः ।` & `खण्डनम् चुम्बकबन्धः 2 6 1 विरोधः ।` (`FA_HARPER_HALL_CEX_PASS`).

4. **P4 — Strict Planted-Fault Polarity & Boundary Rejection Firewall (`ZT-2`):**
   - False-polarity proofs MUST be rejected (`parse == 0`, `compile == 0`, `emit == ""`):
     - `प्रमेयम् स्थानीयबाधा 1 5 9 45 सिद्धम् ।` (same SNF)
     - `खण्डनम् स्थानीयबाधा 1 3 15 45 विरोधः ।` (valid obstruction cannot be refuted)
     - `प्रमेयम् कपटमूलम् 561 सिद्धम् ।` (Carmichael is composite!)
     - `प्रमेयम् कपटमूलम् 100 सिद्धम् ।` (even out of domain)
     - `प्रमेयम् स्तम्भबाधा 4 0 सिद्धम् ।` (dyadic no-go cannot be proved)
     - `प्रमेयम् सन्धितलम् 4 6 12 सिद्धम् ।` (seam-free cannot be proved as seam defect)
     - `प्रमेयम् भ्रमणान्तरम् 1 0 1 1 सिद्धम् ।` (parabolic shift has 0 gap)
     - `प्रमेयम् विंशतिफलकम् 2 1 0 2 सिद्धम् ।` (outside cut window)
     - `प्रमेयम् चुम्बकबन्धः 3 8 4 सिद्धम् ।` (Dirac middle gap closed!)
     - `प्रमेयम् चुम्बकबन्धः 2 6 1 सिद्धम् ।` (reducible flux)

5. **P5 — End-to-End Execution Gate (`--standalone --orders 12 --assert-pass`):**
   - ALL 14 compiled `.hny` executables across Families `26..32` (7 proofs + 7 refutations) MUST execute cleanly under `~/bin/hny` (`./hsc_gate.sh <out.hny> --standalone --orders 12 --assert-pass`, `0 walls`, `0 choices`, `Nothing stepped.`), AND HoneySpeakC's full `verify_all.sh 12` (including `t14`, `t15`, `t16`, stepping audit, zero collisions across 140 ecosystem libs) MUST pass `100%`.
