# Pre-Run Prediction Sheet — Test 05 (`t05_silicon_elf.hny`)

**Library under test:** `src/hsc_silicon.hny` (C5 — Direct Native Silicon ELF-64 Machine-Code Architect: x86-64 O(log T) Jump, x86-64 256-bit AVX2 SIMD, RISC-V 64GC + RVV 1.0 Vector)  
**Law L1 Target:** `--standalone --extra src/hsc_ir.hny --extra src/hsc_silicon.hny --orders 12 --assert-pass` AND `Nothing stepped.`  
**Sealed BEFORE first execution of `t05_silicon_elf.hny`.**

## Predictions
1. `T05_ELF64_WRAP_PASS == 1`:
   - `HSS_VERSION == "v0.1.0"`, `HSS_EM_X86_64 == 62`, `HSS_EM_RISCV == 243`.
   - `hss_elf64_wrap` constructs exact 64-byte `Elf64_Ehdr` (`\x7fELF`, class=2, data=1, ver=1, `e_type=2`, `e_phoff=64`, `e_shoff=0`, `e_ehsize=64`, `e_phentsize=56`, `e_phnum=1`, `e_entry=vaddr+120`) + exact 56-byte `PT_LOAD` `Elf64_Phdr` (`p_type=1`, `p_flags=5`, `p_offset=0`, `p_vaddr=p_paddr=vaddr`, `p_filesz=p_memsz=120+len`, `p_align=4096`) + payload at offset `120` (`0x78`).
   - Passes `hss_verify_elf64` for both `HSS_EM_X86_64` (`vaddr=0x400000`) and `HSS_EM_RISCV` (`vaddr=0x10000`).
2. `T05_X86_JUMP_ELF_PASS == 1`:
   - `hss_emit_x86_jump_elf` emits exact 297-byte executable Linux x86-64 ELF-64 binaries (`e_entry=0x400078`) with `hss_verify_x86_jump_elf == 1` across 4 IR test cases:
     - Case A (`m=1000003, ticks=10^12, a=3, b=5, seed=7`): `hsi_affine_jump == 767`, `hss_x86_jump_ref_exit == 14`, embedded `ticks == 1000000000000` at offset `165`, `m == 1000003` at offset `122`, `seed == 7` at offset `253`.
     - Case B (`m=1000003, ticks=10, a=3, b=5, seed=7`): `hsi_affine_jump == 560963`, `hss_x86_jump_ref_exit == 229`.
     - Case C (`m=1000000007, ticks=10^12, a=5, b=13, seed=42`): `hsi_affine_jump == 20949682`, `hss_x86_jump_ref_exit == 218`.
     - Case D (`m=97, ticks=0, a=5, b=11, seed=83`): zero-tick edge case, `hss_x86_jump_ref_exit == 83`.
   - Exact branch `rel8` offsets (`jz .done = +73`, `jz .skip_cmp = +31`, `jmp .loop = -78 (0xb2)`), trailing `syscall` (`0x0f 0x05`), and alias `hss_emit_x86_64_elf` matches byte-for-byte.
3. `T05_X86_AVX2_ELF_PASS == 1`:
   - `hss_emit_x86_avx2_elf` emits exact 303-byte (`120 + 87 + 96`) executable Linux x86-64 256-bit AVX2 SIMD ELF-64 binaries with `hss_verify_x86_avx2_elf == 1`:
     - Case 1 (`c0=3, bias=5, lanes=[1..8]`): `hss_avx2_ref_exit == 148`.
     - Case 2 (`c0=17, bias=29, lanes=[101..808]`): `hss_avx2_ref_exit == 47`.
     - Case 3 (`c0=100003, bias=7777, lanes=[11,23,37,53,71,89,107,131]`): `hss_avx2_ref_exit == 60`.
   - Exact VEX-encoded AVX2 instructions (`vmovdqu` RIP-relative displacements `79`, `103`, `127`; `vpmulld` `c4 e2 7d 40 c1`; `vpaddd` `c5 fd fe c2`; `vextracti128` `c4 e3 7d 39 c1 01`; `vzeroupper` `c5 f8 77`; `syscall` `0f 05`) and embedded 32-byte `vec_x`/`vec_c`/`vec_b` vectors verified at offsets `207`, `239`, `271`.
4. `T05_RISCV_RVV_ELF_PASS == 1`:
   - `hss_emit_riscv_rvv_elf` emits exact 160-byte (`120 + 40`) RISC-V 64GC + RVV 1.0 vector holding ELF-64 (`e_machine=243`, `e_entry=0x10078`) passing `hss_verify_elf64(..., 243) == 1` and `hss_verify_rvv_words == 1`.
   - All 10 little-endian 32-bit RV64IM + ratified RVV 1.0 machine words for `w=64, c0=3, bias=5` match exact golden encodings (`0x04000513`, `0x00300613`, `0x00500693`, `0x0d0572d7`, `0x0205e087`, `0x96166157`, `0x0226c157`, `0x02076127`, `0x05d00893`, `0x00000073`).
5. `T05_PLANTED_FAULTS_PASS == 1`:
   - All 8 planted faults are deterministically caught (`== 0`): bad ELF magic, wrong `e_machine` (both directions), truncated header (`100` bytes), corrupted `p_filesz`, corrupted RISC-V `ecall`, corrupted `vsetvli` `vtypei`, corrupted x86-64 `syscall`, and corrupted AVX2 VEX prefix.
6. `T05_ALL_PASS == 1` across `--orders 12 --assert-pass` with `0 walls`, `0 choices`, and `Nothing stepped.`.
