# Pre-Run Prediction Sheet — Test 11 (`t11_stepping_audit.hny`)

**Scope under test:** HoneySpeakC v0.2.1 Zero-Slow-Stepping Linearity Audit & Hygiene (`src/hsc_netlist.hny` C6, `src/hsc_parser.hny` C7, `src/hsc_epistemic_abi.hny` C10)  
**Law L1 Target:**
- `src/hsc_netlist.hny`: `--libs 5 --pure-lib --orders 12` (`0 walls`, `0 choices`)
- `src/hsc_parser.hny`: `--libs 6 --pure-lib --orders 12` (`0 walls`, `0 choices`)
- `tests/t11_stepping_audit.hny`: `--libs 10 --orders 12 --assert-pass` (`0 walls`, `0 choices`, `Nothing stepped.`)  
**Sealed BEFORE creating or running `tests/t11_stepping_audit.hny`.**

## Predictions
1. `T11_C7_FIVE_ROADS_PASS == 1`:
   - `hsp_classify_rule` & `hsp_is_step_clean` classify all 5 compiler roads identically to spec:
     - Road `0` (`HSP_ROAD_PURE_ALGEBRA`): `"f(x) = (3 * x + 5) mod 997"` and `"c(a, b) = (a + b) * (a - b)"` -> `0`, `hsp_is_step_clean == 1`.
     - Road `1` (`HSP_ROAD_LINEAR_JUMP`): `"beam(u) = 3 * u + 5 * along(u, 0) -- w=64 m=65537 after 1000000000000 seed=7"` and `"step_jump = beam(h) after 1000000000000"` -> `1`, `hsp_is_step_clean == 1`.
     - Road `2` (`HSP_ROAD_HOLDING_CHOICE`): `"dp(u) = zero(u - 45) * zero(along(u, 0) - 45)"`, `"r = read(holding(square(2), [16, 1], [0..15]), 2, 8)"`, and `"gate_u(u) = (u < 5) * along(u, 0)"` -> `2`, `hsp_is_step_clean == 1`.
     - Road `3` (`HSP_ROAD_UNLABELLED_STEP`, planted faults!): `"walk(x) = until(step(x), done)"` and `"bad_scan(s) = until(scan_s(s, 0), scan_d) at 1"` and `"bad_c(x) = until(f(x), g) -- ordinary note"` -> `3`, `hsp_is_step_clean == 0`!
     - Road `4` (`HSP_ROAD_TAGGED_STEP`, both `-- choice` and `-- no jump` tags): `"walk(x) = until(step(x), done) -- choice step: bounded scan"`, `"hsn_has(t, p) = (until(hsn_fs_s(t, p, 0, hsn_has_e(t, p), 0), hsn_fs_d) at 4) > 0 -- choice hsn_has: bounded Verilog substring check"`, and `"walk(x) = until(step(x), done) -- no jump step: nonlinear state"` -> `4`, `hsp_is_step_clean == 1`.
   - `hsp_has_until` and `hsp_has_step_tag` agree on all positive and negative samples.
2. `T11_PARSE_IR_STEP_GATE_PASS == 1`:
   - `hsp_parse_ir("beam(u) = 3 * u + 5 * along(u, 0) -- w=64 m=65537 after 1000000000000 seed=7")` returns valid canonical IR `[1, 64, 1, 65537, 1000000000000, 3, 5, 0, 0, 7]` (`hsi_ir_valid == 1`).
   - Planted unlabelled `until(` faults inside specs (`"लङ्घनम् w=64 m=997 until(step(x), done)"`, `"beam(u) = until(s(u), d) -- w=64 m=65537 after 1000"`, `"laṅghanam w=32 m=97 until(f(x), g)"`) are ALL rejected with `HSP_INVALID_IR` (`hsi_ir_valid == 0`)!
   - A properly tagged `until(` stencil spec (`"लङ्घनम् w=64 m=997 until(step(x), done) -- choice step: bounded"`) is admitted (`hsi_ir_valid == 1`) with `w=64, m=997`.
3. `T11_NETLIST_HSN_HAS_PASS == 1`:
   - After adding `-- choice hsn_has: bounded Verilog substring check` to `src/hsc_netlist.hny`, `hsn_has` behavior is 100% preserved:
     - Positive checks: `hsn_has(rtl, "module hsc_holding_systolic") == 1`, `hsn_has(rtl, "place[(i + 1) % W]") == 1`, `hsn_has(rtl, "endmodule") == 1`, `hsn_has("abc", "a") == 1`, `hsn_has("abc", "bc") == 1`, `hsn_has("abc", "abc") == 1`.
     - Negative / boundary checks: `hsn_has(rtl, "global_bus") == 0`, `hsn_has("abc", "abcd") == 0`, `hsn_has("abc", "xyz") == 0`, `hsn_has("", "a") == 0`, `hsn_has("abc", "") == 0`.
     - `hsn_verify_verilog(hsn_emit_verilog(ir)) == 1`.
4. `T11_BILINGUAL_12_PARITY_PASS == 1`:
   - `HSE_CMD_COUNT_V2 == 12`, `hsp_deva_iast_all_ok == 1`.
   - For all 12 canonical compiler terms (`0..11`), `hse_cmd_id_v2(HSP_ALL_DEVA at [k]) == k`, `hse_cmd_id_v2(HSP_ALL_IAST at [k]) == k`, and `hse_cmd_id_v2(w) == hsp_cmd_id(w)` for both scripts.
   - Planted unknown commands (`"unknown"`, `"अज्ञातम्"`, `""`) return `HSI_M1` (`-1`) in both `hse_cmd_id_v2` and `hsp_cmd_id`.
5. `T11_ALL_PASS == 1` across `--libs 10 --orders 12 --assert-pass` with `0 walls` and `0 choices`.
