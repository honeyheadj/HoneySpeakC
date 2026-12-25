# Pre-Run Prediction Sheet — Test 14: C13 Native HoneySpeak Witness Compiler (`साक्ष्यसंकलकः` / `sākṣyasaṃkalakaḥ`)

**Target Library:** `/home/kingchipo/AGDEV/honeyspeakc/src/hsc_witness_compiler.hny` (`HSX_VERSION = hsx_version = "v0.4.0"`)  
**Target Test:** `/home/kingchipo/AGDEV/honeyspeakc/tests/t14_witness_compiler.hny`  
**Sealed BEFORE Execution:** SHA-256 recorded in `tests/14_witness_compiler.pred.sha256` prior to creating and running `t14_witness_compiler.hny`.

---

## 1. Section 1 — Library Metadata, Standalone `C1 + C7 + C13` Sovereignty & Bilingual Grammar

- Constants & version:
  - `HSX_VERSION == "v0.4.0"`, `hsx_version == "v0.4.0"`, `HSX_CMD_WITNESS_COMPILER == 14`, `HSX_CMD_COUNT_V5 == 15`.
  - `HSX_MAX_FERM == 1073741824`, `HSX_GB_MAX == 1000000`, `length(hsx_summary) > 80`.
- Pure-library Law L1 independence:
  - `src/hsc_witness_compiler.hny` depends ONLY on `src/hsc_ir.hny` (C1) and `src/hsc_parser.hny` (C7) — ZERO references to C2..C6 or C8..C12.
  - Passes `./hsc_gate.sh src/hsc_witness_compiler.hny --standalone --extra src/hsc_ir.hny --extra src/hsc_parser.hny --pure-lib --orders 12` AND `--libs 12 --pure-lib --orders 12`.
  - Passes `./audit_stepping.sh --strict --c7-check src/hsc_witness_compiler.hny` with `unlabelled_until=0`, `c7_verified=1`, `status=CLEAN`.
- Exact Phonetic Parity (`nsa_sounds`):
  - `nsa_sounds("साक्ष्यसंकलकः") == nsa_sounds("sākṣyasaṃkalakaḥ") == 123873890979435424815925515898111012960` (`decided 1`).
  - All 30 HSX-1.0 Sanskrit vocabulary pairs (4 framing words, 5 role fillers, 20 canonical families, 1 compiler command) satisfy `nsa_sounds(deva) == nsa_sounds(iast)` (`decided 1`).

---

## 2. Section 2 — All 20 Canonical Families (Proofs & Refutations): `Deva == IAST` Bit-Exact Compilation & `step_clean == 1`

For EVERY valid witness across all 20 canonical families (`HSX_FAM_1..20`, covering all 23 HoneySwarm kinds), BOTH the Devanagari statement (`प्रमेयम् ... सिद्धम् ।` / `खण्डनम् ... विरोधः ।`) AND the IAST statement (`prameyam ... siddham |` / `khaṇḍanam ... virodhaḥ |`) MUST:
1. Parse via `hsx_parse_witness(src)` to the exact same 10-element AST `[1, pol, fam, n_args, a0..a5]`.
2. Round-trip identically under `hsx_render_deva(ast)` and `hsx_render_iast(ast)`.
3. Compile via `hsx_compile_witness(src)` to `ok == 1`, `step_clean == 1` (`hsp_is_step_clean(compiled_hny) == 1`), with **100% BYTE-FOR-BYTE IDENTICAL** compiled `.hny` (`hsx_compile_witness(deva) at [3] == hsx_compile_witness(iast) at [3]`), containing all 3 canonical provenance headers (`-- HoneySpeak (Deva):`, `-- HoneySpeak (IAST):`, `-- Compiled-By: HoneySpeakC v0.4.0 Layer C13 (साक्ष्यसंकलकः / sākṣyasaṃkalakaḥ)`).
4. Emit the exact family `ask` verdict tag in compiled `.hny`:
   - Fam 1 (`फर्मा`/`pharmā`): `pol=1` `[101]`, `[2]`, `[998244353]` -> `PS_FERMAT_PASS`; `pol=2` `[15, 3]` (explicit factor), `[15]` (modpow refutation, 0 `until`), `[341]` (Poulet pseudoprime divisor witness) -> `FA_FERMAT_CEX_PASS`.
   - Fam 2 (`द्विमूलयोगः`/`dvimūlayogaḥ`): `pol=1` `[100000, 11, 99989]` -> `PS_GOLDBACH_PASS` (zero `until`, 1,000-place holding `gb_d`).
   - Fam 3 (`घटिकाद्वयम्`/`ghaṭikādvayam`): `pol=1` `[7, 3, 11, 5]` -> `PS_CRT2_PASS`; `pol=2` `[4, 1, 6, 2]` -> `FA_CRT2_CEX_PASS`.
   - Fam 4 (`घटिकात्रयम्`/`ghaṭikātrayam`): `pol=1` `[7, 3, 11, 5, 13, 2]` -> `PS_CRT3_PASS`; `pol=2` `[4, 1, 6, 2, 5, 0]` -> `FA_CRT3_CEX_PASS`.
   - Fam 5 (`क्रमः`/`kramaḥ`): `pol=1` `[2, 11, 10]` -> `PS_ORDER_PASS`; `pol=2` `[2, 11, 5]` -> `FA_ORDER_CEX_PASS`.
   - Fam 6 (`द्वित्रिकोणम्`/`dvitrikoṇam`): `pol=1` `[210]` -> `HSW_P4_STEEL_BAR_PASS`.
   - Fam 7 (`स्फटिकशृङ्खला`/`sphaṭikaśṛṅkhalā`): `pol=1` `[5]`, `[6]`, `[7]` -> `HSW_GCC_GXC_M5_PASS`, `HSW_GCC_GXC_M6_PASS`, `HSW_GCC_GXC_M7_PASS`.
   - Fam 8 (`त्रिकघटिका`/`trikaghaṭikā`): `pol=1` `[3, 5, 7, 1000000000000]` -> `HSW_CRT_TOWER_PASS`.
   - Fam 9 (`षट्कोणम्`/`ṣaṭkoṇam`): `pol=1` `[8, 8, 997, 3]` and `[8, 8, 997, 1000000]` -> `HSW_HEX_JUMP_PASS`; `pol=2` `[8, 8, 15, 3]` -> `FA_HEX_CEX_PASS`.
   - Fam 10 (`प्रमाणपत्रम्`/`pramāṇapatram`): `pol=1` `[4, 1, 6, 3, 12]` (`decided`) and `[4, 1, 6, 3, 24]` (`choice`) AND `pol=2` `[4, 1, 6, 2, 12]` (`wall`) -> `HSW_EPISTEMIC_CRT_PASS`.
   - Fam 11 (`चक्रफलम्`/`cakraphalam`): `pol=1` `[4, 8]` -> `HSW_CYCLO_RES_PASS`.
   - Fam 12 (`चक्रकालः`/`cakrakālaḥ`): `pol=1` `[17, 5]` -> `HSW_CYCLO_CPE_PASS`.
   - Fam 13 (`विद्युत्दुर्बलम्`/`vidyutdurbalam`): `pol=1` `[2]` -> `HSW_EW_U2_PASS`; `pol=2` `[1]` -> `FA_EW_U2_M1_CEX_PASS`.
   - Fam 14 (`वर्णक्रमः`/`varṇakramaḥ`): `pol=1` `[3]` -> `HSW_ALPHA_MSB_PASS`; `pol=2` `[0]` -> `FA_ALPHA_MSB_CEX_PASS`.
   - Fam 15 (`शृङ्खलाचतुष्टयम्`/`śṛṅkhalācatuṣṭayam`): `pol=1` `[11, 17, 2, 3]` -> `HSW_COMP_CHAIN_PASS`; `pol=2` `[15, 17, 2, 3]` -> `FA_COMP_CHAIN_CEX_PASS`.
   - Fam 16 (`सन्धिशृङ्खला`/`sandhiśṛṅkhalā`): `pol=1` `[11, 17]` -> `HSW_COMP_CYCLO_CRT_PASS`; `pol=2` `[15, 17]` -> `FA_CCYC_CEX_PASS`.
   - Fam 17 (`क्षेत्रसन्धिः`/`kṣetrasandhiḥ`): `pol=1` `[2, 3]` -> `HSW_COMP_EW_ALPHA_PASS`; `pol=2` `[1, 3]` -> `FA_CEWA_M1_CEX_PASS`.
   - Fam 18 (`चक्रन्यूनम्`/`cakranyūnam`): `pol=1` `[5, 2]` -> `HSW_COMP_DEFECT_WHEEL_PASS`; `pol=2` `[4, 2]` -> `FA_CDWH_CEX_PASS`.
   - Fam 19 (`कालसन्धिः`/`kālasandhiḥ`): `pol=1` `[17, 5, 13]` -> `HSW_COMP_CPE_CRT_PASS`; `pol=2` `[17, 5, 15]` -> `FA_CCPE_CEX_PASS`.
   - Fam 20 (`मूलसाक्ष्यम्`/`mūlasākṣyam`): `pol=1` `[1..5]` -> `HSW_P4_HE-RQA-03_PASS`, `HSW_P4_HE-PCA-04_PASS`, `HSW_P4_HE-PRM-04_PASS`, `HSW_P4_HE-FIV-02_PASS`, `HSW_P4_HE-HTM-01_PASS`.

---

## 3. Section 3 — Optional Role Filler Words, Whitespace Normalization & `hsx_compile_bundle`

- All 5 bilingual role filler pairs (`घटिका`/`ghaṭikā`, `आधारः`/`ādhāraḥ`, `भाजकः`/`bhājakaḥ`, `समः`/`samaḥ`, `योगः`/`yogaḥ`), leading/trailing spaces, extra spaces, and attached danda (`सिद्धम्।`/`siddham|`) parse to the exact same AST and produce the exact same compiled `.hny` as the canonical minimal form.
- `hsx_compile_bundle(src)` produces exact delimited sections `===HSX_META===`, `===HSX_DEVA===`, `===HSX_IAST===`, `===HSX_HNY===`, `===HSX_END===` matching `Deva == IAST` byte-for-byte.

---

## 4. Section 4 — Strict Planted-Fault & Law ZT-2 Rejection Firewall

ALL of the following malformed / out-of-domain inputs MUST return `HSX_INVALID_AST` (`ok == 0`) from `hsx_parse_witness`, `""` from `hsx_emit_hny` / `hsx_render_deva` / `hsx_render_iast`, and `HSX_INVALID_RES` (`ok == 0, step_clean == 0`) from `hsx_compile_witness`:
- Empty string `""` and whitespace-only `"   "`.
- Mismatched polarity/closing (`प्रमेयम् फर्मा 101 विरोधः ।`, `खण्डनम् फर्मा 15 सिद्धम् ।`).
- Missing terminator (`प्रमेयम् फर्मा 101 सिद्धम्`), trailing garbage (`प्रमेयम् फर्मा 101 सिद्धम् । extra`).
- Unknown family (`प्रमेयम् अज्ञातम् 101 सिद्धम् ।`), unknown middle prose (`प्रमेयम् फर्मा not 101 सिद्धम् ।`), negative numbers (`प्रमेयम् फर्मा -5 सिद्धम् ।`), malformed number (`प्रमेयम् फर्मा 101abc सिद्धम् ।`).
- Wrong arity (Fermat proof with 2 args, Goldbach with 2 args, CRT2 with 3 args, Order with 2 args, CRT Tower with 3 args).
- Out-of-domain parameters:
  - Fermat `m=1`, `m=1073741825`, refutation `m=3`.
  - Goldbach odd `n=101`, `p+q != n` (`100 3 95`), `n=1000002`, refutation polarity.
  - CRT2 `r1 >= m1` (`7 7 11 5`), `m1=1`.
  - Steel-Bar odd `n=211`, `n=2198`, `n=2`.
  - Crystal Chain `k=4`, `k=8`.
  - Hex Jump odd `h=7`, `w=1`.
  - Cyclo Res `n1 == n2` (`4 4`), `n1=1`.
  - Electroweak proof `m=1`, refutation `m=2`.
  - Alpha MSB proof `n=0`, refutation `n=3`.
  - Canon P4 `code_id=0`, `code_id=6`, refutation polarity.
- Additionally, live CLI `compile-witness --verify` MUST REFUSE semantically false witnesses (`प्रमेयम् फर्मा 15 सिद्धम् ।` -> `ps_ok == 0`; `खण्डनम् फर्मा 101 विरोधः ।` -> `cex_ok == 0`; `प्रमेयम् द्विमूलयोगः 10 4 6 सिद्धम् ।` -> `gb_ok == 0`) via `hsc_gate.sh --standalone --orders 12 --assert-pass`!

---

## 5. Section 5 — 15/15 Bilingual Sanskrit Compiler Dispatch (`साक्ष्यसंकलकः` == `sākṣyasaṃkalakaḥ`, ID = 14)

- `hsx_cmd_id_v5("साक्ष्यसंकलकः") == 14` and `hsx_cmd_id_v5("sākṣyasaṃkalakaḥ") == 14`.
- All `15/15` Devanagari == IAST pairs (`0..14`) return matching IDs `0..14` and identical non-empty target plans under `hsx_dispatch_v5(term, ir)`.
- Unknown term `"अज्ञातम्"` returns `HSI_M1` (`-1`) and `""`.

---

## 6. Law L1 Gate, Live Witness Execution, MCP v0.4.0 & 13-Layer Self-Host Fixed Point

- `t14_witness_compiler.hny` ADMITTED both standalone (`C1 + C7 + C13`, `--orders 12 --assert-pass`) and merged (`--libs 13 --orders 12 --assert-pass`).
- Live `honeyspeakc.sh compile-witness --verify` admits BOTH Devanagari and IAST compiled `.hny` witnesses with identical SHA-256 across all checked families.
- `mcp_server.sh` v0.4.0 exposes `11` tools including `hsc_compile_witness` and `15/15` bilingual dispatch.
- `honeyspeakc.sh self-host` achieves `libs_loaded=13` with `STAGE1_SHA256 == STAGE2_SHA256`.
- `0` symbol collisions across all `13` HSC libs + `45` HoneySpeak + `67` HoneyMind + `12` HoneySwarm libs.
