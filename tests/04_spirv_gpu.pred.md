# Pre-Run Prediction Sheet — Test 04 (`t04_spirv_gpu.hny`)

**Library under test:** `src/hsc_spirv.hny` (C4 — Direct SPIR-V 1.3 GPU Compute Binary Emitter & Verifier)  
**Law L1 Target:** `--standalone --extra src/hsc_ir.hny --extra src/hsc_spirv.hny --orders 12 --assert-pass` AND `Nothing stepped.`  
**Sealed BEFORE first execution.**

## Predictions
1. `T04_SPIRV_HEADER_STENCIL_PASS == 1`:
   - `ir_st = hsi_ir_stencil(256, 1, 997, 1000000, 3, 5, 0, 7, 11)` compiles via `hsv_emit_spv(ir_st)` to an exact **844-byte** (`211`-word, `51`-instruction) NUL-safe SPIR-V 1.3 binary identical to `hsv_emit_stencil_spv(ir_st)`.
   - 5-word SPIR-V header: Word 0 = `119734787` (`0x07230203`), Word 1 = `66304` (`0x00010300`, SPIR-V 1.3), Word 2 = `1213421891` (`0x48535943` = `"HSYC"`), Word 3 = `37` (`Bound = max_id(36) + 1`), Word 4 = `0` (`Schema`).
   - `OpEntryPoint GLCompute %21 "main" %18` begins at word 10 (`hsv_op(6, 15) = 393231`), embeds exact `"main"` LE word `1852399981` (`0x6e69616d`) at word 13 and NUL word `0` at word 14.
   - Last word (word 210) is `65592` (`0x00010038` = `OpFunctionEnd`).
   - `hsv_verify_spv(spv_st) == 1`, `hsv_verify_ir_spv(spv_st, ir_st) == 1`, `hsv_verify_gate_spv(spv_st) == 0`.
2. `T04_SPIRV_CONST_PARAM_PASS == 1`:
   - `hsv_spv_consts(spv_st)` dynamically extracts `[256, 3, 5, 7, 997]` from the `OpConstant` instruction stream.
   - Second stencil IR `ir_st2 = hsi_ir_stencil(1024, 1, 65521, 100, 17, 29, 0, 41, 3)` emits an 844-byte valid binary with extracted constants `[1024, 17, 29, 41, 65521]`, passes `hsv_verify_ir_spv(spv_st2, ir_st2) == 1`, and rejects cross-IR mismatch `hsv_verify_ir_spv(spv_st2, ir_st) == 0`.
3. `T04_SPIRV_GATE_SHADER_PASS == 1`:
   - `ir_gt = hsi_ir_gate(128, 257, 13, 19, 5)` compiles via `hsv_emit_spv(ir_gt)` to an exact **896-byte** (`224`-word, `54`-instruction) SPIR-V 1.3 choice-gate binary identical to `hsv_emit_gate_spv(ir_gt)` with `Bound = 40` (`max_id(39) + 1`) and `OpTypeBool` + `OpIEqual` + `OpSelect` implementing `zero(...)`.
   - Passes `hsv_verify_spv(spv_gt) == 1`, `hsv_verify_gate_spv(spv_gt) == 1`, `hsv_verify_ir_spv(spv_gt, ir_gt) == 1`, with extracted constants `[128, 13, 0, 19, 257]` and final word `65592` (`OpFunctionEnd`).
   - `hsv_emit_gate_spv(ir_st)` directly builds a valid 896-byte neighbor-coupled choice-gate shader with constants `[256, 3, 5, 7, 997]`.
4. `T04_PLANTED_FAULTS_REJECTED_PASS == 1`:
   - All 9 planted faults strictly return `hsv_verify_spv == 0`:
     1. Corrupt magic word (`0x07230200`)
     2. Truncated binary (-4 bytes, `840` bytes)
     3. Corrupted `OpFunctionEnd` (`OpReturn` at final word)
     4. Corrupt `Schema != 0` (`Schema = 1`)
     5. Wrong SPIR-V version (`0x00010000` v1.0)
     6. SSA Bound violation (`Bound = 20 <= max_id(36)`)
     7. Misaligned byte length (`845` bytes, `len mod 4 != 0`)
     8. Zero word-count instruction mid-stream (`wc = 0`)
     9. SPIR-V §2.4 section-order inversion (`OpMemoryModel` before `OpCapability`)
5. `T04_ALL_PASS == 1` across `--orders 12` with `0 walls`, `0 choices`, and `Nothing stepped.` on both emission and verification.
