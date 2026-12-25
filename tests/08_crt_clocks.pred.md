# Pre-Run Prediction Sheet — Test 08 (`t08_crt_clocks.hny`)

**Library under test:** `src/hsc_crt_clocks.hny` (C8 — Multi-Prime Clock Lowering & Exact CRT "True Size Last" Silicon Architect, `HE-OPN-02` / `HE-CRT-07`)  
**Law L1 Target:** `--libs 6 --extra src/hsc_crt_clocks.hny --orders 12 --assert-pass` AND `Nothing stepped.`  
**Sealed BEFORE first creation/execution of `t08_crt_clocks.hny`.**

## Predictions

1. `T08_CRT_TOWER_PASS == 1`:
   - `HSC_VERSION == "v0.2.0"`, `HSC_P1 == 65537` ($2^{16}+1$), `HSC_P2 == 786433` ($3 \cdot 2^{18}+1$), `HSC_P3 == 998244353` ($119 \cdot 2^{23}+1$).
   - `HSC_REACH2 == 51540459521` and exact 3-prime product `HSC_REACH3 == 51449972667863334913` (`> 5.14e19 > 2^64 = 18446744073709551616`).
   - Fermat modular inverses (closed-form 44-bit `hsc_inv_prime`, zero `until`):
     - `hsc_inv_prime(HSC_P1, HSC_P2) == 71495` (`(65537 * 71495) mod 786433 == 1`).
     - `hsc_inv_prime((HSC_P1 * HSC_P2) mod HSC_P3, HSC_P3) == 452983277`.
   - Exact 3-clock Garner CRT round-trip for huge > 64-bit integer `X = 40000000000000000001 < HSC_REACH3`:
     - `hsc_to_clocks3(X, HSC_P1, HSC_P2, HSC_P3) == [14681, 612813, 691994037]`.
     - `hsc_from_clocks3(14681, 612813, 691994037, HSC_P1, HSC_P2, HSC_P3) == 40000000000000000001`.
   - Boundary round-trips for `0`, `1`, and `HSC_REACH3 - 1 == 51449972667863334912` all exact.
   - Carry-free 3-clock arithmetic (`hsc_clk3_add`, `hsc_clk3_mul`, `hsc_clk3_pow`) with true size reconstructed ONLY at the very end:
     - `1234567890 * 9876543210` computed across 3 independent prime lanes reconstructs to exact `12193263111263526900`.
     - `3 ^ 40` via `hsc_clk3_pow` reconstructs to exact `12157665459056928801`.
     - `hsc_clk3_add` for `20000000000000000000 + 20000000000000000001` reconstructs to exact `40000000000000000001`.
   - Planted CRT fault: corrupting clock-2 residue `r2 -> (r2 + 1) mod HSC_P2` yields a reconstructed integer `!= 40000000000000000001` (fault deterministically caught).

2. `T08_EMIT_CRT_HNY_PASS == 1`:
   - `hsc_emit_crt_hny(3, 5, 7, 1000000000000)` and `hsc_emit_crt_hny(5, 11, 42, 10)` emit non-empty, deterministic standalone Honey V1 `.hny` programs (`length > 2000`, distinct SHA-256 `digest`).
   - Exact reference recurrence at `T = 10^12` mod `HSC_REACH3` equals `27314754779279261317` and matches `hsc_from_clocks3_v(hsc_clk3_affine(3, 5, 7, 1000000000000, HSC_P1, HSC_P2, HSC_P3), HSC_P1, HSC_P2, HSC_P3)`.
   - Standalone emitted `.hny` file passes `./hsc_gate.sh --standalone --orders 12 --assert-pass` (`0 walls`, `0 choices`, `Nothing stepped.`).

3. `T08_X86_CRT_ELF_PASS == 1`:
   - `hsc_emit_crt_x86_elf(p1, p2, p3, a, seed, ticks)` emits exact `391`-byte executable Linux x86-64 ELF-64 binaries (`e_machine=62`, `e_entry=0x400078`, `hss_verify_elf64 == 1`, `hsc_verify_crt_x86_elf == 1`) with exact jump displacements (`jz +83`, `jz +36`, `jmp -88 (0xa8)`) and trailing `syscall` (`0x0f 0x05`).
   - Exact pure-HoneySpeak reference exit codes `(r1 + 3*r2 + 7*r3) mod 251` across 4 cases (all verified live on this Linux x86-64 CPU + `readelf -h -l` + `objdump -d -M intel`):
     - Case A (`a=3, seed=7, ticks=10^12`): `r = [448, 264121, 434456958]`, exit code **`29`**.
     - Case B (`a=5, seed=42, ticks=10`): exact `42 * 5^10 = 410156250`, `r = [25704, 424657, 410156250]`, exit code **`127`**.
     - Case C (`a=17, seed=123456, ticks=0`): zero-tick edge case, exit code **`80`**.
     - Case D (`a=29, seed=999999999, ticks=10^12`): large-seed $10^{12}$-tick stress case, exit code **`4`**.
   - Embedded 64-bit immediates verified at exact offsets (`p1` at `122`, `p2` at `132`, `p3` at `142`, `ticks` at `212`).

4. `T08_SPV_CRT_GPU_PASS == 1`:
   - `hsc_emit_crt_spv(HSC_P1, HSC_P2, 256, 3, 5, 7)` and `hsc_emit_crt_spv(HSC_P2, HSC_P3, 128, 7, 11, 13)` emit exact `964`-byte (`241`-word) SPIR-V 1.3 binaries (`Magic=0x07230203`, `Version=0x00010300`, `Generator=0x48535943 "HSYC"`, `Bound=41`, `58` instructions) with 3 StorageBuffers (`Binding 0`: input, `Binding 1`: clock-`p1` output, `Binding 2`: clock-`p2` output).
   - Both pass pure-HoneySpeak `hsv_verify_spv == 1` and `hsc_verify_crt_spv == 1`, and Linux `file` identifies `Khronos SPIR-V binary, little-endian, version 0x010300, generator 0x48535943`.
   - 2-clock GPU lane reference `(v_self=100000, v_right=200000)` produces residues `[54804, 513574]` whose 2-clock Garner CRT `hsc_from_clocks2` recovers exact `1300007`.

5. `T08_PLANTED_FAULTS_PASS == 1`:
   - All 7 independent planted faults are deterministically caught (`== 0`):
     - Corrupted CRT residue (`r2 + 1`) fails true-size equality.
     - Corrupted x86-64 ELF magic byte fails `hss_verify_elf64` & `hsc_verify_crt_x86_elf`.
     - Corrupted x86-64 `syscall` opcode fails `hsc_verify_crt_x86_elf`.
     - Corrupted x86-64 loop `jmp` displacement fails `hsc_verify_crt_x86_elf`.
     - Corrupted SPIR-V magic byte fails `hsv_verify_spv` & `hsc_verify_crt_spv`.
     - Corrupted SPIR-V `Binding 2` literal fails `hsc_verify_crt_spv`.
     - Corrupted SPIR-V `p2` constant word fails `hsc_verify_crt_spv`.

6. `T08_ALL_PASS == 1` across `--orders 12 --assert-pass` with `0 walls`, `0 choices`, `HONEY_TRACE=1` (`0` stepping), and `hny measure` (`100 of 100 orders`).
