# Pre-Run Prediction Sheet — Test 07 (`t07_parser_linearity.hny`)

**Library under test:** `src/hsc_parser.hny` (C7 — Pure-HoneySpeak Source → IR Parser, Linearity Classifier & 12-Term `Deva == IAST` Front-End, `v0.2.0`)  
**Law L1 Target:**
- `src/hsc_parser.hny`: `--libs 1 --pure-lib --orders 12` (`0 walls`, `0 choices`)
- `tests/t07_parser_linearity.hny`: `--libs 6 --extra src/hsc_parser.hny --orders 12 --assert-pass` (`0 walls`, `0 choices`, `at once (in the slots)` & `Nothing stepped.`)  
**Sealed BEFORE creating or running `tests/t07_parser_linearity.hny`.**

## Predictions
1. `T07_PLANE_LEX_COMMENT_PASS == 1`:
   - On a 32-byte stage-$2^8$ holding encoding `"f(x) = x + 1 -- \"ok\"\ng(y) = y\n  "`, `hsp_plane_lex_counts(r)` returns exact parallel counts `[lines=2, eqs=2, parens=4, spaces=10, dashes=2, quotes=2]` (`at once (in the slots)`).
   - 1-turn local `along(r, 0)` neighbor product `hsp_comment_pair_count(r)` == `1` and `hsp_has_comment_pair(r)` == `1` (`at once (in the slots)`).
   - Planted negative check: on a 16-byte holding encoding `"a = x - y - 1\n  "` (two non-adjacent dashes `45`), `dashes == 2` while `hsp_comment_pair_count == 0` and `hsp_has_comment_pair == 0`.
2. `T07_SOURCE_TO_IR_PASS == 1`:
   - Bilingual Sanskrit Stencil directives (`"लङ्घनम् w=64 m=65537 ticks=1000000000000 c0=3 cr=5 seed=7"` and `"laṅghanam w=64 m=65537 ticks=1000000000000 c0=3 cr=5 seed=7"`) AND raw Honey V1 rule syntax (`"beam(u) = 3 * u + 5 * along(u, 0) -- w=64 m=65537 after 1000000000000 seed=7"`) ALL parse to the exact same 10-element C1 IR `[1, 64, 1, 65537, 1000000000000, 3, 5, 0, 0, 7]`.
   - Bilingual SPIR-V stencil directives (`"कणकूटः w=256 m=997 c0=3 cr=5 bias=7"` and `"kaṇakūṭaḥ w=256 m=997 c0=3 cr=5 bias=7"`) parse identically to `[1, 256, 1, 997, 1000, 3, 5, 0, 7, 1]`.
   - Bilingual gate directives (`"कणकूटः zero w=64 m=97 c0=1 bias=0"` and `"kaṇakūṭaḥ gate w=64 m=97 c0=1"`) parse identically to `[3, 64, 1, 97, 1000, 1, 0, 0, 0, 1]` (`kind=3`).
   - Bilingual affine directives (`"शिलायन्त्रम् m=1000003 ticks=1000000000000 c0=3 bias=5 seed=7"` and `"śilāyantram m=1000003 ticks=1000000000000 c0=3 bias=5 seed=7"`) parse identically to `[2, 64, 1, 1000003, 1000000000000, 3, 0, 0, 5, 7]` (`kind=2`).
   - Choice-between-jumps (`"cbj w=16 h=16 m=257 ticks=5 c0=1 cr=1 seed=9"`) parses to `[4, 16, 16, 257, 5, 1, 1, 0, 0, 9]` (`kind=4`).
   - Omitted-key defaults (`"लङ्घनम्"`) parse to `[1, 64, 1, 997, 1000, 1, 0, 0, 0, 1]`.
   - Word-boundary & duplicate-key extraction: `hsp_get_kv_int("param=99 w=32 w=64 m=997", "m", 11) == 997`, `hsp_get_kv_int("param=99 w=32 w=64 m=997", "w", 11) == 32`, `hsp_get_kv_int("beam(u) = u -- after 777", "ticks", 1000) == 777`.
   - Planted faults (empty string, unrecognized text, `w=-64`, `m=1`, `ticks=-10`, `w=abc`, and unlabelled `until(` inside spec) ALL return `HSP_INVALID_IR` (`[0,0,0,0,0,0,0,0,0,0]`, `hsi_ir_valid == 0`).
3. `T07_LINEARITY_CLASSIFIER_PASS == 1`:
   - Pure algebra (`"f(x) = (3 * x + 5) mod 997"`) → `HSP_ROAD_PURE_ALGEBRA == 0`, `hsp_is_step_clean == 1`.
   - Linear `along` / `after` rules (`"beam(u) = 3 * u + 5 * along(u, 0)"`, `"res = beam(h) after 1000000000000"`) → `HSP_ROAD_LINEAR_JUMP == 1`, `hsp_is_step_clean == 1`.
   - Parallel holding choice rules (`"dp(u) = zero(u - 45) * zero(along(u, 0) - 45)"`, `"r = read(holding(square(2), [16, 1], [0..15]), 2, 8)"`, `"bad_lin(u) = (u < 5) * along(u, 0)"`) → `HSP_ROAD_HOLDING_CHOICE == 2`, `hsp_is_step_clean == 1`.
   - Unlabelled slow-stepping planted fault (`"walk(x) = until(step(x), done)"`) → `HSP_ROAD_UNLABELLED_STEP == 3`, `hsp_is_step_clean == 0`!
   - Tagged choice/no-jump steps (`"-- choice"`, `"-- no jump"` with `until(`) → `HSP_ROAD_TAGGED_STEP == 4`, `hsp_is_step_clean == 1`.
4. `T07_E2E_COMPILE_CHAIN_PASS == 1`:
   - `hsp_parse_ir(...)` → `hsj_emit_hny(...)` compiles Sanskrit Deva and raw Honey V1 stencil specs to bit-identical jump-only `.hny` containing `"after 1000000000000"` and `"along(u, 0)"` with `hsp_is_step_clean == 1`; affine and CBJ parsed IRs also compile to valid clean `.hny`.
   - `hsp_parse_ir("कणकूटः w=256 m=997 c0=3 cr=5 bias=7")` and its IAST equivalent → `hsv_emit_spv(...)` emit bit-identical `844 B` SPIR-V 1.3 binaries (`hsi_u32le_at == 119734787`, `hsv_verify_spv == 1`).
   - `hsp_parse_ir("कणकूटः zero w=64 m=97 c0=1 bias=0")` → `hsv_emit_spv(...)` emits a valid `896 B` Gate SPIR-V 1.3 binary (`hsv_verify_spv == 1`).
5. `T07_DEVA_IAST_12_PASS == 1`:
   - `HSP_VERSION == "v0.2.0"`, all 12/12 `Deva == IAST` canonical HoneySpeakC terms (`0..11`, C1–C10) resolve identically via `hsp_cmd_id` with `hsp_deva_iast_all_ok == 1` (`0` `until`).
   - Planted unknown/out-of-bounds faults: `hsp_cmd_id("unknown") == -1`, `hsp_cmd_id("") == -1`, `hsp_deva_iast_pair_ok(12) == 0`, `hsp_deva_iast_pair_ok(-1) == 0`.
6. `T07_ALL_PASS == 1` across `--orders 12 --assert-pass` with `0 walls`, `0 choices`, `at once (in the slots)`, and `Nothing stepped.`.
