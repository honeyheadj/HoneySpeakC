# Pre-Run Prediction Sheet — Test 06 (`t06_netlist_dispatch.hny`)

**Library under test:** `src/hsc_netlist.hny` (C6 — Direct Synthesizable Verilog-2001 Systolic Netlist & Master Bilingual Dispatch)  
**Law L1 Target:** `--standalone --extra src/hsc_ir.hny --extra src/hsc_netlist.hny --orders 12 --assert-pass`  
**Sealed BEFORE first execution.**

## Predictions
1. `T06_VERILOG_EMIT_VERIFY_PASS == 1`:
   - `hsn_emit_verilog` compiles stencil IR `hsi_ir_stencil(16, 1, 997, 1000000, 3, 5, 7, 11, 13)` into synthesizable Verilog-2001 RTL (`length > 200`, 100% `Nothing stepped.`) passing `hsn_verify_verilog == 1` and containing exact parameterized header (`W = 16`, `STAGE_M = 997`, `C0 = 3`, `CR = 5`, `CL = 7`, `BIAS = 11`, `SEED = 13`), strictly local `along` wires `place[(i + 1) % W]` and `place[(i + W - 1) % W]` (`HE-MOV-06`), synchronous `always @(posedge clk or posedge rst)`, `assign is_zero[i]`, `% STAGE_M`, `total_zero`, `place0_out`, and `endmodule`.
   - Also emits verified Verilog-2001 RTL for affine IR `hsi_ir_affine(1000003, 1000000000000, 3, 5, 7)`, gate IR `hsi_ir_gate(64, 97, 1, 0, 1)`, and negative coefficient IR (`c0 = 0 - 1` normalized cleanly to `C0 = 996` mod `997`).
2. `T06_GATE_SUMMARY_PASS == 1`:
   - `hsn_gate_counts` returns exact physical resource counts `[16, 512, 32, 1]` for `W = 16` (`places = 16`, `flip_flops = 512`, `local_along_wires = 32`, `cycles_per_tick = 1`) and `[64, 2048, 128, 1]` for `W = 64`.
   - `hsn_emit_gate_summary` emits valid structural JSON containing `"places":16`, `"flip_flops":512`, `"local_along_wires":32`, `"global_bus_wires":0`, `"cycles_per_tick":1`, `"counts":[16,512,32,1]`, and `"HE-MOV-06"`.
3. `T06_PLANTED_FAULTS_CAUGHT_PASS == 1`:
   - Empty RTL `""` is rejected (`hsn_verify_verilog == 0`).
   - Truncated RTL missing `endmodule` is rejected (`hsn_verify_verilog == 0`).
   - Mutated RTL missing local `along` wrap (`place[(i + 1) % W]` replaced by global bus) is rejected (`hsn_verify_verilog == 0`).
   - Mutated RTL missing async reset (`always @(posedge clk)` without `or posedge rst`) is rejected (`hsn_verify_verilog == 0`).
   - Short stub `<= 200` bytes containing required keywords is rejected (`hsn_verify_verilog == 0`).
4. `T06_BILINGUAL_DISPATCH_7OF7_PASS == 1`:
   - All 7 canonical Sanskrit terms match identically across Devanagari and IAST (`hsn_cmd_id` `0..6` AND exact `hsn_dispatch(deva, ir) == hsn_dispatch(iast, ir)`, non-empty, `Nothing stepped.`):
     `मधुवाक्संकलकः`/`madhuvāksaṃkalakaḥ`, `संकलकः`/`saṃkalakaḥ`, `वृक्षशोधनम्`/`vṛkṣaśodhanam`, `लङ्घनम्`/`laṅghanam`, `कणकूटः`/`kaṇakūṭaḥ`, `शिलायन्त्रम्`/`śilāyantram`, `परिपथजालम्`/`paripathajālam`.
   - Unknown commands (`"अज्ञातम्"`, `"unknown"`, `""`) return `hsn_cmd_id == -1` and `hsn_dispatch == ""`.
   - All 7 dispatched plan strings are pairwise distinct, and target `6` reports `places=16, ff=512, local_wires=32, cycles=1`.
5. `T06_ALL_PASS == 1` across `--orders 12` with `0 walls`, `0 choices`, `Nothing stepped.` for emitters/dispatch, and `summed at once` for `hsn_has` verification.
