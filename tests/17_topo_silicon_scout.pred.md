# Pre-Run Sealed Prediction Sheet — Test 17: Layer C12 v0.5.0 Native Silicon Topological Scouts

**Sealed Before Test Execution (`HE-FLH-05`)**  
**Test File:** `tests/t17_topo_silicon_scout.hny`  
**Target Layer:** `src/hsc_scout_silicon.hny` (`Layer C12 v0.5.0`, ZERO `until()`, ZERO Rust/C/LLVM/Python)  
**Gate:** `./hsc_gate.sh tests/t17_topo_silicon_scout.hny --libs 13 --orders 12 --assert-pass`

---

## Sealed Predictions

| ID | Invariant / Test | Expected Exact Result |
|---|---|---|
| **P1** | **Pure-HoneySpeak Topological Oracles (`Nothing stepped.`)** | `HSK_TOPO_VERSION == "v0.5.0"`, `HSK_VERSION == "v0.3.1"` (100% backward compatible with `t13`). `hsk_holo_str_8(1) == "GRGGGGGG"`, `hsk_holo_count_8(1) == 7`, `hsk_holo_str_16(1) == "GRGGGGGGGGGGGGGG"`, `hsk_holo_str_8(3) == "GGGGGGGG"`, `hsk_holo_str_8(0) == "GGRGGGGG"`. `hsk_snf_str_8(1) == "EEOEEOEE"`, `hsk_snf_count_8(1) == 2`, `hsk_snf_str_16(1) == "EEOEEOEEOEEOEEOE"`, `hsk_snf_str_8(3) == "OEEOEEOE"`, `hsk_snf_count_8(3) == 3`. `hsk_ico_str_8(0, 4) == "IIIOOOOO"`, `hsk_ico_count_8(0, 4) == 3`, and `hsk_ico_spv_ref_lane` matches `hsk_ico_pass` 100% across inside & outside `Q(phi)` triples (`[1,1,1], [2,1,1], [3,1,1], [2,0,0], [0,0,0]`). -> `["T17_TOPO_ORACLES_PASS", 1]` |
| **P2** | **Bare-Metal Linux x86-64 Holonomy-Gap Scout ELF-64 (`hsk_holo_elf`) + Planted Faults** | `hsk_holo_elf(1, 16)`, `hsk_holo_elf(0, 8)`, `hsk_holo_elf(3, 256)` all pass `hsk_verify_holo_elf` with `HSK_HO_ELF_LEN == 264`, exact `sub rsp, 288`, `mov r12, base_a`, `mov r13, count`, and `syscall` (`0f 05`). Clamping `count=0 -> 1` and `count=500 -> 256` is bit-exact. Planted byte corruptions (`offset 0`, `offset 120`, final syscall byte) and truncation are strictly refused (`== 0`). -> `["T17_HOLO_X86_ELF_PASS", 1]` |
| **P3** | **Bare-Metal Linux x86-64 SNF Obstruction Scout ELF-64 (`hsk_snf_elf`) + Planted Faults** | `hsk_snf_elf(1, 16)`, `hsk_snf_elf(3, 8)`, `hsk_snf_elf(0, 16)` (clamped `base_k=1`) all pass `hsk_verify_snf_elf` with `HSK_SN_ELF_LEN == 321`, exact embedded `base_k`, `count`, Euclidean `div` loop (`HSE_X86_GCD_LOOP`), and `syscall` (`0f 05`). Planted byte corruptions (`offset 0`, `offset 120`, final syscall byte) and truncation are strictly refused (`== 0`). -> `["T17_SNF_X86_ELF_PASS", 1]` |
| **P4** | **Bare-Metal Linux x86-64 Icosahedral Cut Scout ELF-64 (`hsk_ico_elf`) + Planted Faults** | `hsk_ico_elf(0, 8, 4)` and `hsk_ico_elf(0, 16, 9)` pass `hsk_verify_ico_elf` with `HSK_IC_ELF_LEN == 317`, exact embedded `base_a`, `count`, `2*r_sq`, and `syscall`. Planted byte corruptions and truncation are strictly refused (`== 0`). -> `["T17_ICO_X86_ELF_PASS", 1]` |
| **P5** | **Direct Khronos SPIR-V 1.3 Icosahedral Cut GPU Compute Shader (`hsk_ico_spirv`) + Planted Faults** | `hsk_ico_spirv(4)` and `hsk_ico_spirv(9)` emit exact `1332 B` (`333` words, `76` instructions, `Bound=62`), passing `hsv_verify_spv`, `hsv_verify_gate_spv`, and `hsk_verify_ico_spirv` with embedded constants `[64, 2, 5, 2*r_sq, 2147483648]`. Planted faults (`r_sq=0 -> HSI_EMPTY`, wrong `r_sq`, corrupted magic byte) are strictly refused (`== 0`). -> `["T17_ICO_SPIRV_PASS", 1]` |
| **P6** | **Live Bare-Metal Linux x86-64 CPU Execution & `file`/`readelf` Parity (`verify_all.sh`)** | Emitted `holo_1_16.elf` executes live on CPU with stdout `"GRGGGGGGGGGGGGGG"` and exit code `15`; `snf_1_16.elf` executes live on CPU with stdout `"EEOEEOEEOEEOEEOE"` and exit code `5`; `ico_0_8_4.elf` executes live on CPU with stdout `"IIIOOOOO"` and exit code `3`; `ico_r4.spv` is `1332 B` and identified by `file` as `SPIR-V binary, little-endian, version 0x010300, generator 0x48535943`. |
