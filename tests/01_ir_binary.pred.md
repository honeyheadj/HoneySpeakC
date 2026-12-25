# Pre-Run Prediction Sheet — Test 01 (`t01_ir_binary.hny`)

**Library under test:** `src/hsc_ir.hny` (C1 — Canonical Jump/Holding IR & NUL-Safe Binary Algebra)  
**Law L1 Target:** `--standalone --extra src/hsc_ir.hny --orders 12 --assert-pass` AND `Nothing stepped.`  
**Sealed BEFORE first execution.**

## Predictions
1. `T01_NUL_SAFE_BINARY_PASS == 1`:
   - `hsi_cat4(hsi_b1(127), hsi_b1(69), hsi_b1(76), hsi_b1(70))` emits exact 4-byte ELF magic `[0x7f, 0x45, 0x4c, 0x46]`.
   - `hsi_u32le(0x07230203)` (SPIR-V magic) packs exact little-endian bytes `[0x03, 0x02, 0x23, 0x07]`, and `hsi_u32le_at(..., 0) == 119734787`.
   - `hsi_u64le(4194304)` (`0x400000` ELF virtual address) preserves embedded `0x00` bytes (`hsi_byte_at == 0` at offsets `0, 1, 3, 4, 5, 6, 7` and `0x40` at offset `2`), and round-trips `hsi_u64le_at == 4194304`.
   - `hsi_pad_to` & `hsi_align16` pad cleanly with exact `0x00` bytes without altering earlier bytes.
2. `T01_AFFINE_JUMP_44BIT_PASS == 1`:
   - `hsi_pow_mod(2, 1000000000000, 1000003)` (1 trillion ticks!) evaluates in closed-form `O(log T)` with **ZERO `until`** (`Nothing stepped.`), matching Fermat's reduction `2 ^ (10^12 mod 1000002) mod 1000003`.
   - `hsi_affine_jump(3, 5, 7, 10, 1000003)` matches exact 10-step recurrence (`3^10 * 7 + 5 * (3^10 - 1) / 2 mod 1000003 = 560963`).
   - `hsi_affine_jump` split-cut check: `jump(T1 + T2) == jump(T2)` starting from `jump(T1)` for `T1 = 377777`, `T2 = 622223` (`T = 1,000,000`)!
3. `T01_HOLDING_PARALLEL_SCAN_PASS == 1`:
   - On a 16-byte stage-$2^8$ holding `[97, 40, 120, 41, 32, 61, 32, 120, 32, 43, 32, 49, 10, 98, 61, 10]`, `hsi_count_byte_plane` counts `=` (`61`) == `2` and `\n` (`10`) == `2` in 1 parallel turn (`Nothing stepped.`).
4. `T01_IR_DESCRIPTOR_PASS == 1`:
   - All 4 canonical IR constructors (`stencil`, `affine`, `gate`, `cbj`) pass `hsi_ir_valid == 1`; malformed IR (kind 0 or modulus 1) fails `hsi_ir_valid == 0` (planted fault caught!).
5. `T01_ALL_PASS == 1` across `--orders 12` with `0 walls`, `0 choices`, and `Nothing stepped.`.
