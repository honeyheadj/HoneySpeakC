# Pre-Run Prediction Sheet — Test 09 (`t09_geometry_silicon.hny`)

**Library under test:** `src/hsc_geometry.hny` (C9 — Honey Model Geometry, 31-Plane Synaptic `HE-PCA-04`, Steel-Bar Fold `HE-GSB-02` & Crystal-Chain `M_5`/`M_6`/`M_7` Silicon Backend, `v0.2.0`)  
**Law L1 Target:** `--libs 6 --extra src/hsc_geometry.hny --orders 12 --assert-pass` AND `Nothing stepped.` (ZERO `until` loops)  
**Sealed BEFORE first execution of `t09_geometry_silicon.hny`.**

## Predictions
1. `T09_HEX_HNY_EMIT_PASS == 1`:
   - `HSG_VERSION == "v0.2.0"`.
   - `hsg_emit_hex_hny(8, 8, 997, 1000000, 3, 2, 7)` emits a standalone jump-only `.hny` program (> 500 bytes) on `holding(hexagonal(2), [8, 8], [0..63])` with prime clock `read(hsg_s0, 997, 1)`, 6-neighbor symmetric hexagonal beam `along(u, 0..5)`, `after 1000000` jump + alternate-cut `after 500000` + `after 500000` verification.
   - `hsg_emit_hex_hny(16, 16, 65537, 1000000, 5, 1, 11)` emits a distinct non-empty program.
   - Invalid parameters (odd row count `h=7`, `w=1`, `p=1`, negative `ticks=-1`) cleanly return `""`.
   - Live standalone execution of the emitted `8x8` `T=1000000` hex jump program passes `./hsc_gate.sh --standalone --orders 12 --assert-pass` with `at once (in the slots)` and `0` stepping.
2. `T09_HEX_SPIRV_2D_PASS == 1`:
   - `hsg_emit_hex_spv(8, 8, 997, 3, 2)` emits an exact `1608`-byte (`402`-word, `90`-instruction, `Bound = 76`) SPIR-V 1.3 GPU compute shader binary (`hsv_hdr_ok == 1`, `hsg_verify_hex_spv == 1` via 2×`hsv_walk_64` + `hsv_verify_walk_ok` and Linux `file` recognizing SPIR-V 1.3).
   - Header matches `0x07230203` (`119734787`), v1.3 (`66304`), `HSYC` (`1213421891`), `Bound=76`, `Schema=0`.
   - `OpExecutionMode %main LocalSize 8 8 1` verified at words `16..21` (`393232, 21, 17, 8, 8, 1`).
   - Reads BOTH `gl_GlobalInvocationID.x` (word `152 == 11`) and `gl_GlobalInvocationID.y` (word `161 == 12`).
   - Extracted constants via `hsg_spv_consts` match `[8, 3, 2, 8, 997]`, with `w-1 = 7` (word `120`), `h-1 = 7` (word `124`), `2` (word `128`), and trailing `OpFunctionEnd` (`65592`, word `401`).
   - Second parameterized case `(16, 12, 65521, 5, 7)` emits `1608` bytes with `hsg_spv_consts == [16, 5, 7, 12, 65521]`, `w-1 = 15`, `h-1 = 11`; odd row `h = 7` returns empty `[0, 0]`.
3. `T09_HEX_VERILOG_2D_PASS == 1`:
   - `hsg_emit_hex_verilog(8, 8, 997, 3, 2)` and `hsg_emit_hex_verilog(16, 12, 65521, -1, 2)` emit synthesizable 2D 6-neighbor Verilog-2001 systolic mesh RTL (`module hsc_hex_systolic`) passing `hsg_verify_hex_verilog == 1` (zero-`until` structural prefix + body verification covering 6 strictly local neighbor wires `n0_e..n5_nd`, odd-row stagger `XD`, `% STAGE_M`, `always @(posedge clk or posedge rst)`, and `endmodule`).
   - Negative `c0 = -1` normalizes modulo `65521` to `C0 = 65520`; `hsg_hex_gate_counts(8, 8) == [64, 2048, 384, 1]`; odd row `h = 7` returns `""`.
4. `T09_PCA31_AVX2_ELF_PASS == 1`:
   - Exact Honey Model 31-plane constants: `HSG_SQ_PLANES == 15`, `HSG_HEX_PLANES == 10`, `HSG_TEN_PLANES == 6`, `HSG_TOTAL_PLANES == 31`, `HSG_STEPS_31P == 120`, `hsg_pca31_partition_ok(0) == 1`.
   - `hsg_emit_pca31_avx2_elf` emits exact `346`-byte (`120 + 98 + 128`) executable Linux x86-64 256-bit AVX2 SIMD ELF-64 binaries passing `hss_verify_elf64(..., 62) == 1` and `hsg_verify_pca31_avx2_elf == 1`.
   - Exact RIP-relative displacements (`90, 114, 138, 162`) and 4×8=32 lane layout (`0..14` = `sq_w`, `15..24` = `hex_w`, `25..30` = `ten_w`, lane `31` = `0` guard at offset `342`) verified.
   - Reference & live native AVX2 CPU exit codes: `(4, 6, 10) -> 180`, `(7, 11, 13) -> 42`, `(1, 1, 1) -> 31`.
5. `T09_GSB_WHEEL_AVX2_PASS == 1`:
   - `hsg_wheel_metrics(k)` returns exact tuples `[5, 2310, 480, 11, 229]`, `[6, 30030, 5760, 13, 238]`, `[7, 510510, 92160, 17, 43]`, and `[0, 0, 0, 0, 0]` for invalid `k = 4, 8`.
   - `hsg_emit_gsb_hny(n)` emits valid standalone 1-turn `HE-GSB-02` Steel-Bar Fold witness `.hny` for even `n = 4, 100, 2048` (and `""` for `n = 2, 99, 2050`), passing standalone `--orders 12 --assert-pass`.
   - `hsg_emit_wheel_avx2_elf(k)` for `k = 5, 6, 7` emits exact `394`-byte (`120 + 114 + 160`) executable Linux x86-64 AVX2 SIMD ELF-64 binaries passing `hss_verify_elf64(..., 62) == 1` and `hsg_verify_wheel_avx2_elf == 1`, with exact embedded Euler product factors and live native AVX2 CPU exit codes `229` (`M_5`), `238` (`M_6`), and `43` (`M_7`).
6. `T09_PLANTED_FAULTS_PASS == 1`:
   - All 10 independent planted faults (corrupted SPIR-V magic, wrong LocalSize, SSA Bound violation, corrupted `OpFunctionEnd`, truncated SPIR-V; empty/truncated/corrupted Verilog; corrupted PCA31 guard lane 31 and `vpaddd`; corrupted wheel `vpmulld` and `syscall`) are deterministically rejected (`== 0`).
7. `T09_ALL_PASS == 1` across `--libs 6 --extra src/hsc_geometry.hny --orders 12 --assert-pass` with `0 walls`, `0 choices`, and `Nothing stepped.`.
