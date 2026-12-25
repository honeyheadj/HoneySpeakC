# Pre-Run Prediction Sheet — Test 03 (`t03_jump_lower.hny`)

**Library under test:** `src/hsc_jump_lower.hny` (C3 — Algebraic Jump & Holding Lowering Pass `लङ्घनम्`)  
**Law L1 Target:** `--standalone --extra src/hsc_ir.hny --extra src/hsc_jump_lower.hny --orders 12 --assert-pass` AND empirical standalone `--orders 12 --assert-pass` + `HONEY_TRACE=1` execution of all 4 emitted `.hny` programs  
**Sealed BEFORE first execution.**

## Predictions
1. `T03_EXPECTED_AFFINE_PASS == 1`:
   - `HSJ_VERSION == "v0.1.0"`.
   - `hsj_expected_affine(hsi_ir_affine(1000003, 1000000000000, 3, 5, 7))` equals exact split-cut `T1 = 500000000000` followed by `T2 = 500000000000` with ZERO `until` (`Nothing stepped.`).
   - `hsj_expected_affine(hsi_ir_affine(1000003, 10, 3, 5, 7)) == 560963` and `hsj_expected_affine(hsi_ir_affine(1000003, 0, 3, 5, 7)) == 7`.
2. `T03_EMIT_ALL_FOUR_KINDS_PASS == 1`:
   - `kind = 1` stencil (`w=64, h=1, p=65537, T=10^12, c0=3, cr=5, cl=0, seed=7`): `hsj_emit_hny` matches `hsj_emit_stencil_hny`, `length > 400`; bidirectional stencil (`cl=2`) emits longer source containing the `along(u, 2)` term.
   - `kind = 2` affine (`m=1000003, T=10^12, a=3, b=5, seed=7`): `hsj_emit_hny` matches `hsj_emit_affine_hny`, `length > 900`.
   - `kind = 3` gate on both stage-$2^8$ (`w=64, m=256, c0=1, bias=251`) and prime stage (`w=64, m=97, c0=1, bias=0`): `hsj_emit_hny` matches `hsj_emit_gate_hny`, both `length > 400` and distinct.
   - `kind = 4` Choice-Between-Jumps (`w=16, h=16, m=257, t1=5, c0=1, cr=1, seed=9` small-tick whole-number validated AND `w=64, h=1, m=65537, t1=1000000` far-tick alternate-cut validated): `hsj_emit_hny` matches `hsj_emit_cbj_hny`, both `length > 600`.
3. `T03_PLANTED_FAULT_INVALID_IR_PASS == 1`:
   - Malformed IRs (`kind=0`, `kind=5`, `m=1`, `w=0`, `ticks=-1`) return `""` (`length == 0`) with zero walls.
   - Cross-kind direct emitter calls (`hsj_emit_stencil_hny(ir2)`, `hsj_emit_affine_hny(ir1)`, `hsj_emit_gate_hny(ir4)`, `hsj_emit_cbj_hny(ir3a)`) all return `""` (planted fault caught!).
4. `T03_DETERMINISTIC_DIGEST_PASS == 1`:
   - `digest(...)` of all 4 emitted programs are pairwise distinct and bit-exact reproducible across `hsj_emit_hny` vs direct emitters.
5. `T03_ALL_PASS == 1` across `--orders 12` with `0 walls`, `0 choices`, and `Nothing stepped.`, AND all 4 emitted standalone `.hny` programs pass `hsc_gate.sh --standalone --orders 12 --assert-pass` and execute at `T = 10^12` in milliseconds under `HONEY_TRACE=1` with ZERO slow stepping.
