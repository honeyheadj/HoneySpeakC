# HoneySpeakC (`मधुवाक्संकलकः`) — Technical Compiler Specification

## 1. Frozen `C1` (`src/hsc_ir.hny`) Public Contract (Prefix `hsi_` / `HSI_`)

All sibling compiler modules (`C2`–`C6`) may build directly on these frozen `C1` primitives (100% pure HoneySpeak, zero `until` loops, zero forward refs, zero `\` escapes, `Nothing stepped.`):

### Binary Byte-Stream Algebra (Exact NUL-Safe BigInt Representation `[val, nbytes]`)
Because Honey `text([0])` strips NUL bytes while `bytes(val, nbytes)` emits **every exact byte including `0x00`**, all binary targets (SPIR-V, x86-64 AVX2 ELF, RISC-V RVV ELF) represent a byte stream as a 2-element pair `[val, nbytes]` where `0 <= val < 256 ^ nbytes` (big-endian byte order: first byte emitted is most significant):

- `hsi_empty` = `[0, 0]`
- `hsi_b1(b)` = `[((b mod 256) + 256) mod 256, 1]`
- `hsi_cat(a, b)` = `[((a at [0]) * (256 ^ (b at [1]))) + (b at [0]), (a at [1]) + (b at [1])]`
- `hsi_cat3(a, b, c)` .. `hsi_cat8(a, b, c, d, e, f, g, h)` — balanced tree concatenation (`Nothing stepped.`)
- `hsi_u16le(v)` — 2-byte little-endian `[val, 2]`
- `hsi_u32le(v)` — 4-byte little-endian `[val, 4]`
- `hsi_u64le(v)` — 8-byte little-endian `[val, 8]`
- `hsi_u32be(v)` — 4-byte big-endian `[val, 4]`
- `hsi_zeros(k)` = `[0, k]` — $O(1)$ zero padding of ANY byte length `k` (`Nothing stepped.`!)
- `hsi_pad_to(s, target_len)` = `hsi_cat(s, hsi_zeros((target_len - (s at [1])) * (target_len > (s at [1]))))`
- `hsi_byte_at(s, idx)` — exact byte at 0-based position `idx` inside stream `s = [val, len]`: `((s at [0]) div (256 ^ (((s at [1]) - 1) - idx))) mod 256` (`O(1)` exact arithmetic, zero stepping!)
- `hsi_u32le_at(s, byte_off)` — read 32-bit little-endian word at `byte_off` in `O(1)` (`Nothing stepped.`!)
- `hsi_emit_bytes(s)` = `bytes(s at [0], s at [1])` — emits exact raw binary bytes including all `0x00` bytes!

### Parallel Holding Byte Classification & Prime-Clock Hashing (`HE-NLM-02`, `HE-SIL-22`)
- `hsi_clock_hash(t, p)` = `t mod p` — exact `O(1)` prime-clock fingerprint of ANY text `t` (a text IS one integer in $\mathbb{Z}/256^k$!)
- `hsi_byte_is_eq(r, c)` = `zero(r - c)` — all-places-at-once byte test on stage $2^8$ holding `r = read(file_h, 2, 8)`
- `hsi_count_byte(r, c)` = `total(lift(hsi_byte_is_eq(r, c) after 1, 15))` — counts all occurrences of byte `c` across the entire file in **1 parallel turn** (`Nothing stepped.`)!
- `hsi_nl` = `text([10])`, `hsi_tab` = `text([9])`, `hsi_dq` = `text([34])`

### Canonical Jump/Holding IR Descriptor Tuple
Every compiled HoneySpeak kernel is represented uniformly as a compact IR descriptor consumed by **ALL FOUR backends** (`C3` Jump-Honey, `C4` SPIR-V GPU, `C5` x86-64/AVX2 & RISC-V/RVV ELF, `C6` Verilog Systolic Netlist):
```
IR = [kind, width, height, stage_m, ticks, c_self, c_right, c_left, bias, init_seed]
```
- `kind = 1`: **Linear-Light 1D/2D `along` Stencil** (`u' = (c_self*u + c_right*along(u, 0) + c_left*along(u, 2) + bias) mod stage_m`, jumps `ticks` in $O(\log T)$!)
- `kind = 2`: **Scalar Linear Recurrence / Modular Power Jump** (`x' = (c_self*x + bias) mod stage_m`, jumps `ticks` in $O(\log T)$ via binary squaring!)
- `kind = 3`: **All-Places-at-Once Choice-Gate Plane** (`out[i] = zero((c_self*in[i] + bias) mod stage_m)`, 1 parallel turn!)
- `kind = 4`: **Choice-Between-Jumps** (`jump(t1) -> zero choice -> jump(t2)` per `honey_shape` Road #1!)

---

## 2. Target Specifications

### Target A — Tree-Shaker (`C2`: `src/hsc_treeshake.hny`, prefix `hst_` / `HST_`)
- **Graph Reachability via Parallel Holding / Matrix Jump (`Nothing stepped.`):**
  - Given an $N \times N$ adjacency holding `adj` on `square(2)` (where `adj at [dst, src] = 1` iff symbol `src` references `dst`) and a root vector `roots`, transitive reachability is computed by **Boolean reachability doubling (`⌈log₂ N⌉` squarings)** or linear-light propagation — **zero per-edge `until` loops!**
- **Devanagari == IAST Compiler Surface Front-End:**
  - Maps all 7 canonical Sanskrit compiler commands (`मधुवाक्संकलकः`, `संकलकः`, `वृक्षशोधनम्`, `लङ्घनम्`, `कणकूटः`, `शिलायन्त्रम्`, `परिपथजालम्`) and their IAST equivalents into identical canonical IR opcodes (`0..6`).
- **Real Library Graph Closure:**
  - Works seamlessly with `honeyspeakc.sh treeshake <bundle.hny> <entry_expr>` to strip a `3.38 MiB` (`17,388`-symbol) bundle down to its exact minimal dependency closure (`< 15 KiB`, `> 99%` dead code removed!) verified bit-exact by `~/bin/hny`!

### Target B — Algebraic Jump & Holding Lowering (`C3`: `src/hsc_jump_lower.hny`, prefix `hsj_` / `HSJ_`)
- Compiles IR descriptors (`kind = 1, 2, 3, 4`) into **standalone executable jump-only `.hny` source text**:
  - `kind = 1` → Emits `holding(square(2), [W, H], ...)`, `read(..., p, 1)` prime clock, `beam(u) = c_self * u + c_right * along(u, 0) + ...`, and **`beam(h) after T`** ($O(\log T)$ jump even for $T = 10^{12}$!).
  - `kind = 2` → Emits closed-form modular geometric/power-jump formula (zero `until`!).
  - `kind = 3` → Emits 1-turn all-places-at-once `read(h, 2, 8)` + `zero(...)` + `total(lift(..., 15))` plane!
  - `kind = 4` → Emits `Choice-Between-Jumps` (`jump(t1)` → `cut` → `jump(t2)`) with alternate-cut cross-check!
- Also provides `hsj_eval_ir_jump(ir)` evaluating `kind=2` in exact $O(\log T)$ binary squaring inside HoneySpeak (`Nothing stepped.` for fixed bit-width, or exact algebraic formula) so every backend can cross-check its native silicon execution against the exact mathematical ground truth!

### Target C — Direct SPIR-V 1.3 Compute Shader Binary (`C4`: `src/hsc_spirv.hny`, prefix `hsv_` / `HSV_`)
- Emits raw binary SPIR-V 1.3 (`bytes(spv at [0], spv at [1])`) with:
  - Header (5 words): `0x07230203` (Magic), `0x00010300` (v1.3), `0x48535943` (`"HSYC"` generator), exact `Bound`, `0` (Schema).
  - Exact SPIR-V §2.4 section order:
    1. `OpCapability Shader`
    2. `OpMemoryModel Logical GLSL450`
    3. `OpEntryPoint GLCompute %main "main" %gl_GlobalInvocationID`
    4. `OpExecutionMode %main LocalSize 64 1 1`
    5. `OpDecorate` (`BuiltIn GlobalInvocationId`, `ArrayStride 4`, `BufferBlock`, `MemberDecorate Offset 0`, `DescriptorSet 0`, `Binding 0` input holding, `Binding 1` output holding)
    6. Types & Constants (`void`, `u32`, `v3u32`, runtime array, `StorageBuffer` struct, constants `0`, `1`, `width`, `c_self`, `c_right`, `bias`, `stage_m`)
    7. Global variables (`%gl_GlobalInvocationID`, `%buf_in`, `%buf_out`)
    8. `%main` function executing the exact parallel `holding` kernel (`idx = gl_GlobalInvocationID.x`, `nbr = (idx + 1) % W`, `val = (c_self * in[idx] + c_right * in[nbr] + bias) % stage_m`, `out[idx] = val`, `OpReturn`, `OpFunctionEnd`).
- Pure-HoneySpeak **SPIR-V 1.3 Structural Verifier** (`hsv_verify_spv(spv)`) validates magic, version, 4-byte alignment, exact instruction walk / word bounds, section monotonicity, non-zero bound, `OpEntryPoint`, `OpReturn`, `OpFunctionEnd`, and catches planted faults!

### Target D — Direct Native Silicon ELF-64 Machine Code (`C5`: `src/hsc_silicon.hny`, prefix `hss_` / `HSS_`)
1. **x86-64 + AVX2 SIMD Linux ELF-64 (`hss_emit_x86_64_elf(ir)` & `hss_emit_x86_avx2_elf(ir)`):**
   - Exact 64-byte ELF-64 Header (`\x7fELF`, ELFCLASS64=2, ELFDATA2LSB=1, EV_CURRENT=1, ET_EXEC=2, EM_X86_64=62, `e_entry = 0x400078`, `e_phoff = 64`, `e_phnum = 1`).
   - Exact 56-byte `PT_LOAD` Program Header (`p_type=1`, `p_flags=PF_R|PF_X=5`, `p_offset=0`, `p_vaddr=0x400000`, `p_filesz=total`, `p_memsz=total`, `p_align=0x1000`).
   - **Real Native x86-64 Linear-Jump Binary-Squaring Executable (`hss_emit_x86_64_elf`):** Computes `(c_self ^ ticks * init_seed) mod stage_m` (or affine jump) using real 64-bit x86-64 machine instructions (`mov`, `imul`, `div`, `test`, `shr`, `jnz`), puts `result mod 251` in `rdi`, and invokes Linux `syscall` (`rax=60`, `sys_exit`) — **executable directly on this Linux machine (`./out.elf; echo $?`) with ZERO C/Rust/assembler!**
   - **Real 256-bit AVX2 SIMD Parallel-Lane Holding Executable (`hss_emit_x86_avx2_elf`):** Loads 8 packed 32-bit holding lanes into `ymm0` / `ymm1`, executes real VEX-encoded AVX2 SIMD instructions (`vmovdqu`, `vpmulld`, `vpaddd`, `vmovd` lane extraction, `vzeroupper`) computing 8 holding places in 1 SIMD cycle, and exits with exact lane checksum via Linux `syscall` — **disassembled cleanly by `objdump -d -M intel` AND executed natively on this AVX2 CPU!**
2. **RISC-V 64GC + RVV 1.0 Vector Linux ELF-64 (`hss_emit_riscv_rvv_elf(ir)`):**
   - Exact 64-byte ELF-64 Header (`EM_RISCV = 243`, `e_flags = 0x5` RVC+double-float or `0x0` RV64I+V, `e_entry = 0x10078`) + 56-byte `PT_LOAD` RX header.
   - Real 32-bit little-endian RV64IM + RVV 1.0 machine instructions (`addi`, `mul`, `remu`, `vsetvli`, `vle32.v`, `vmul.vv`, `vadd.vv`, `vse32.v`, `ecall`) verified by `/usr/bin/readelf` AND an independent pure-HoneySpeak RV64/RVV opcode decoder!

### Target E — Direct Synthesizable Hardware Netlist (`C6`: `src/hsc_netlist.hny`, prefix `hsn_` / `HSN_`)
- Emits **synthesizable Verilog-2001 RTL** (`module hsc_holding_systolic`) directly mapping any IR holding `[width, stage_m, c_self, c_right, c_left, bias]` into:
  - Synchronous `always @(posedge clk or posedge rst)` register bank (`place[0 .. W-1]`),
  - Strictly local combinational wires (`along_right = place[(i + 1) % W]`, `along_left = place[(i + W - 1) % W]` — zero global bus per `HE-MOV-06`!),
  - Modular stage arithmetic + `zero` combinational comparator port (`is_zero[0 .. W-1]`) + parallel reduction output (`total_zero`).
- Includes pure-HoneySpeak RTL structural/syntax/port verifier (`hsn_verify_verilog`) + `v0.1.0` 7-term dispatch (`hsn_dispatch`).

---

## 3. `v0.2.0`–`v0.5.0` Model-Complete & General Native Compiler Layers (`C7`–`C15`)

### Layer C7 — Source → IR Parser, Linearity Classifier & 12-Term Registry (`src/hsc_parser.hny`, `hsp_` / `HSP_`)
- Parallel stage-$2^8$ byte-plane lexer (`hsp_plane_lex_counts`, `hsp_is_dash_pair` using `along(u, 0)` at once in the slots).
- Direct Source → Canonical C1 IR parser (`hsp_parse_ir`) supporting both bilingual Sanskrit directives and raw Honey V1 rules (`beam(u) = 3 * u + 5 * along(u, 0) -- w=64 m=65537 after 1000000000000 seed=7`).
- Automatic Linearity & Slow-Stepping Classifier (`hsp_classify_rule`, `hsp_is_step_clean`): flags unlabelled `until(` as `HSP_ROAD_UNLABELLED_STEP = 3` and rejects it from clean compilation.
- 12-Term `Deva == IAST` compile-time registry (`HSP_ALL_DEVA`, `HSP_ALL_IAST`, `hsp_cmd_id`, `hsp_deva_iast_all_ok`).

### Layer C8 — Multi-Prime Clock Lowering & Exact Garner CRT (`src/hsc_crt_clocks.hny`, `hsc_` / `HSC_`)
- Implements `HE-OPN-02` / `HE-CRT-07` ("True Size Last") over 3 carry-free 30-bit NTT-friendly prime clocks (`HSC_P1 = 65537`, `HSC_P2 = 786433`, `HSC_P3 = 998244353`, exact reach `51,449,972,667,863,334,913 > 2^{64}`).
- Exact closed-form Fermat inverses (`hsc_inv_prime`) and Garner CRT reconstruction (`hsc_from_clocks3`), standalone CRT `.hny` emitter (`hsc_emit_crt_hny`), live bare-metal 3-clock $10^{12}$-tick Linux x86-64 ELF-64 (`hsc_emit_crt_x86_elf`, `391 B`), and 2-clock parallel SPIR-V 1.3 GPU shader (`hsc_emit_crt_spv`, `964 B`, 3 StorageBuffers).

### Layer C9 — Honey Model Geometry, 31-Plane Synaptic, Steel-Bar Fold & `M_7` Wheels (`src/hsc_geometry.hny`, `hsg_` / `HSG_`)
- 2D `hexagonal(2)` 6-neighbor compilers (`hsg_emit_hex_hny`, `1,608 B` SPIR-V 1.3 `LocalSize 8 8 1` `hsg_emit_hex_spv` verified by upgraded 128-instruction `hsv_verify_spv`, and `1,788 B` Verilog-2001 systolic mesh `hsg_emit_hex_verilog`).
- 31-plane `HE-PCA-04` AVX2 SIMD ELF-64 (`hsg_emit_pca31_avx2_elf`, `346 B`, 15 square + 10 hex + 6 tenfold + 1 zero guard lane).
- Zero-`here` `HE-GSB-02` Steel-Bar Fold standalone witness emitter (`hsg_emit_gsb_hny`, exact 14-prime sieve up to `n = 2048`).
- `M_5`/`M_6`/`M_7` (`2,310` / `30,030` / `510,510`) Wheel AVX2 SIMD ELF-64 emitters (`hsg_emit_wheel_avx2_elf`, `394 B` each, 8 coprime `M_3=30` spokes lifted by parallel `vpmulld`).

### Layer C10 — 6-Standing Epistemic Silicon ABI, RTL Equivalence Prover & 3-Layer Unifier (`src/hsc_epistemic_abi.hny`, `hse_` / `HSE_`)
- First-class 6-standing native ABI (`decided=1`, `a choice=2`, `a wall=3`, `learned=4`, `new=5`, `silent=6`, zero standing promotion) with live bare-metal `299 B` Linux x86-64 CRT Epistemic Judge ELF-64 (`hse_emit_judge_x86_elf` returning native exit codes `1/2/3/6`).
- Pure-HoneySpeak cycle-accurate Verilog RTL equivalence prover (`hse_prove_rtl_equiv_8`) proving `Verilog(tick T) == Honey(after T)` individually across all 8 places at `T=4` and `T=8`.
- Three-Layer HoneySpeak Nativity Unifier (`45` HoneySpeak + `11` HoneySpeakC + `11` HoneySwarm = `67` native / `127` ecosystem libs, `0` collisions) and 12/12 `Deva == IAST` master dispatch (`hse_dispatch_v2`).

### Layer C11 — Honey Model `v0.90` Physics & Cyclotomic Silicon Compiler (`src/hsc_model_physics.hny`, `hsm_` / `HSM_`)
- **Zero `until()` Loops (`Nothing stepped.`):** `126` definitions, `total_until=0`, `100 of 100 orders` invariance.
- **CYCLOTOMIC (`HE-AMA-05`, `HE-GFC-01`, `HE-GFC-04`, `HE-CPE-01`):**
  - Exact prime-power cyclotomic resultant `|Res(Φ_r, Φ_s)| = p^{φ(min(r,s))}` (`hsm_res_phi`).
  - Exact group-ring defect tower `|G_{p^k}| = p^{(p^k - 1)/(p - 1)}` and `|Γ_n / Γ_n^#| = |G_n|^2` verified against `disc(Z[C_n]) = n^n` for `n = 5, 8, 9, 12, 20` (`hsm_defect_tower`).
  - 5-block cyclotomic period-`13,860` (`{4, 5, 7, 9, 11}`, `14` conjugate planes) residue-rotation kernel compiled directly to live `259 B` 256-bit AVX2 SIMD ELF-64 (`hsm_emit_cpe_avx2_elf`: `(17,5)` & `(13877,5)` exit `175`, sub-period `+1260` exits `19`) and `844 B` SPIR-V 1.3 GPU shader (`hsm_emit_cpe_spv`).
- **ELECTROWEAK (`HE-U2E-06`, `HE-RMC-04`, `HE-CCT-01`) & ALPHA (`HE-AIC-04`, `HE-MSB-02`):**
  - Exact `U(2) ≅ (SU(2) × U(1))/μ₂` charge relation `2Q = 2T_3 + Y`, `m=1` abelian vs `m=2` non-abelian commutator `[E_12, E_21] = E_11 - E_22`, `Hom_{C_4×C_6}(V_4, V_6) = 0` via `det(g_4 - I_2) = 2 != 0`, linear Maxwell-scale orbit `α_eff^{-1}(k·λ) = k·α_eff^{-1}(λ)`, and `N`-Dirac vectorlike anomaly cancellation (`U(1)^3 = 0`, mixed grav `= 0`, `Σ N_c Q^2 = N`).
  - Live `243 B` bare-metal Linux x86-64 ELF-64 (`hsm_emit_ew_x86_elf`: `n=3 -> 5`, `n=100 -> 102`), 3 standalone Law L1 `.hny` witnesses (`hsm_emit_model_hny`), and `13/13` `Deva == IAST` dispatch (`hsm_dispatch_v3`, adding `क्षेत्रगणितम्` == `kṣetragaṇitam`).

### Layer C12 — Native Silicon Batch Scout Compiler (`src/hsc_scout_silicon.hny`, `hsk_` / `HSK_`)
- **Zero `until()` Loops (`Nothing stepped.`):** `95` definitions, `total_until=0`, `100 of 100 orders` invariance.
- **Bare-Metal Linux x86-64 Batch Fermat Base-2 Scout ELF-64 (`hsk_emit_fermat_batch_x86_elf`, `301 B`):** Sweeps `1..256` consecutive odd integers up to `2^{31}-1` using native 64-bit `mul`/`div` modular exponentiation, writes exact `'P'/'C'` stream directly via Linux `sys_write`, and exits with `hits mod 251` (`256` moduli near `10^9` in `0.274 ms`, `~184 ns/modulus`).
- **256-Bit AVX2 8-Lane Coprime-30 Wheel Sieve ELF-64 (`hsk_emit_wheel_sieve_avx2_elf`, `341 B`):** Executes real `vmovdqu`/`vpbroadcastd`/`vpcmpeqd`/`vpor`/`vmovmskps`/`vzeroupper` returning exact 8-bit survivor mask (`base_odd=101 -> 91`).
- **Khronos SPIR-V 1.3 Batch Scout GPU Shader (`hsk_emit_scout_spv`, `960 B`, `57` insts, `LocalSize 64 1 1`):** `hsv_verify_spv == 1`, plus `14/14` `hsk_dispatch_v4` (`शिलावेगः` == `śilāvegaḥ`).

### Layer C13 — Native HoneySpeak Witness Compiler (`src/hsc_witness_compiler.hny`, `hsx_` / `HSX_`)
- **Standalone Minimal Dependency (`C1 + C7` ONLY):** `225` definitions, `0` unlabelled `until()` (`audit_stepping.sh --strict --c7-check` = `CLEAN`), merges cleanly at position `#13` (`0` collisions across `130` ecosystem libs) AND runs standalone with just `C1 + C7 + C13` (`~3 ms/compile` in persistent `hny talk --bytes`).
- **Frozen Bilingual Witness Grammar (`HSX-1.0`, `Deva == IAST` verified via `nsa_sounds`):**
  - Proof (`pol = 1`): `प्रमेयम् <FAM_DEVA> <args...> सिद्धम् ।` == `prameyam <FAM_IAST> <args...> siddham |`
  - Refutation (`pol = 2`): `खण्डनम् <FAM_DEVA> <args...> विरोधः ।` == `khaṇḍanam <FAM_IAST> <args...> virodhaḥ |`
  - Optional role filler words (`घटिका`/`ghaṭikā`, `आधारः`/`ādhāraḥ`, `भाजकः`/`bhājakaḥ`, `समः`/`samaḥ`, `योगः`/`yogaḥ`) tolerated and stripped to canonical form.
- **All 32 Canonical Families (covering all 36 HoneySwarm kinds):** Fermat (`फर्मा`), 1M Goldbach (`द्विमूलयोगः`), 2/3-Clock CRT (`घटिकाद्वयम्`, `घटिकात्रयम्`), Multiplicative Order (`क्रमः`), Steel-Bar Fold (`द्वित्रिकोणम्`), `M_5`/`M_6`/`M_7` Crystal Chains (`स्फटिकशृङ्खला`), 3-Prime NTT CRT Tower (`त्रिकघटिका`), 2D `hexagonal(2)` Jump (`षट्कोणम्`), 6-Standing Epistemic CRT (`प्रमाणपत्रम्`), Cyclotomic Resultants (`चक्रफलम्`), Period-13,860 (`चक्रकालः`), Electroweak `U(2)` (`विद्युत्दुर्बलम्`), Alpha `N`-Dirac (`वर्णक्रमः`), 4-Lemma Compositional Chain (`शृङ्खलाचतुष्टयम्`), S12 Composed Families (`सन्धिशृङ्खला`, `क्षेत्रसन्धिः`, `चक्रन्यूनम्`, `कालसन्धिः`), Canon Phase-4 Witnesses (`मूलसाक्ष्यम्` 1..5), `v0.4.1` Families 21–25 (`द्वादशभेदः`, `सन्धिबाधा`, `द्वादशभ्रमणम्`, `मानकिरणः`, `द्विघातवलयः`), and `v0.4.2` Families 26–32 (SNF Obstruction, Korselt-Carmichael, Tower Lift, Gluing Seam, Holonomy Gap, Icosahedral Shell, Harper-Hall).
- **Public API:** `HSX_VERSION`, `hsx_parse_witness(src)`, `hsx_render_deva(ast)`, `hsx_render_iast(ast)`, `hsx_emit_hny(ast)` (always emits 3 canonical provenance headers; `SHA-256(Deva) == SHA-256(IAST)` byte-for-byte), `hsx_compile_witness(src)` (verifies `hsp_is_step_clean(hny) == 1`), `hsx_compile_bundle(src)` (`===HSX_META===`..`===HSX_END===` for `hny talk --bytes`), and `15/15` `hsx_cmd_id_v5` / `hsx_dispatch_v5` adding ID 14 `साक्ष्यसंकलकः` == `sākṣyasaṃkalakaḥ`.

### Layer C14 — General Pure-HoneySpeak Tokenizer & AST Parser (`src/hsc_ast_parser.hny`, `hsa_` / `HSA_`, `वाक्यविन्यासः`, `v1.3.0`)
- Depends ONLY on `C1` (`src/hsc_ir.hny`), `0` unlabelled `until()` (`status=CLEAN`), preserves `HSA_VERSION..HSA_V12_VERSION` and adds `HSA_V13_VERSION = "v1.3.0"`.
- Line-by-line `O(line)` tokenizer, 64-bucket pure-functional duplicate-fn hash table (`hsa_ht64_put`/`hsa_ht64_get`), `O(1)` cons-cell stacks, wall-proof UTF-8 byte/slice accessors, `[a..b]` range literals (`HSA_TK_DOTDOT = 30`, `HSA_ND_RANGE = 11`), arbitrary-length decimal BigInt literals (`> 2^61 - 1`), bilingual Devanagari/IAST/English tokenizer (`कार्यम्`/`kāryam`, `पृच्छ`/`pṛccha`, `विभज्य`/`vibhajya`, `शेषः`/`śeṣaḥ`, `अनन्तरम्`/`anantaram`/`after`, `यदि`/`yadi`, `तर्हि`/`tarhi`, `अन्यथा`/`anyathā`, `ask`, `div`, `mod`, `at`, `supply`, `-- choice`/`-- no jump` annotations, `;`/`|`/`।` terminators, UTF-8 string literals).
- Canonical bilingual Sanskrit builtin normalization (`hsa_norm_var` & `hsa_norm_call`, verified `Deva == IAST` via `nsa_sounds` with 0 ecosystem collisions): `सम्पूर्णम्`/`sampūrṇam -> whole`, `अनुपातः`/`anupātaḥ -> ratio`, `कुलम्`/`kulam -> total`, `धारणम्`/`dhāraṇam -> holding`, `अनुदिशम्`/`anudiśam -> along`, `अत्र`/`atra -> here`, `शून्यम्`/`śūnyam -> zero`, `उन्नयनम्`/`unnayanam -> lift`, `दैर्घ्यम्`/`dairghyam -> length`, `भाजकाः`/`bhājakāḥ -> divisors`, `चिह्नम्`/`cihnam -> sign` — guaranteeing `SHA-256(Deva ELF) == SHA-256(IAST ELF)`.
- Explicit-stack Shunting-Yard precedence parser supporting first-class Lists, Ranges `[a..b]`, bilingual right-associative nested conditionals (`यदि <cond> तर्हि <then> अन्यथा <else>` -> `[HSA_ND_SEL, cond, then_e, else_e]` with strict syntax rejection of unmatched/malformed clauses), short-circuit select, general runtime `at`, `HSA_OP_AFTER` (`after`/`अनन्तरम्`/`anantaram`, prec `55`), compiled `until(step(args...), done)` strictly gated on `-- choice` annotation, and strict refusal of unannotated `until()`, duplicate functions, and 0-ask programs.

### Layer C15 — Sovereign Single-Source Native Linux x86-64 `HNY64` ELF-64 Compiler (`src/hsc_native_x86.hny`, `hsb_` / `HSB_`, `यन्त्रसंकलकः`, `v1.3.0`)
- Depends ONLY on `C1 + C5 + C14`, `0` unlabelled `until()` (`status=CLEAN`), preserves `HSB_VERSION..HSB_V12_VERSION`, `HSB_R6_OFFS..HSB_R12_OFFS`, `hsb_cache_sz(0)==65536`, `hsb_cache_sz(4094)==65536`, `hsb_cache_sz(4095)==69632`, and `hsi_len(HSB_RT_BLOCK) == HSB_R9_OFF_LCM + hsi_len(HSB_R9_LCM)`, adding `HSB_V13_VERSION = "v1.3.0"`, `HSB_LB_RT13_MAX = 81`, and `HSB_R13_OFFS` (length `82`). **Single source of truth** (compiles directly with `progs/hsc_compile_cli.hny` -> `out/hsc_compile.elf`; retired `progs/hsc_compiler.hny` archived in `_to_delete/`).
- **Codegen & Runtime Fast Paths (`v1.2.0`–`v1.3.0`):**
  - **Self-Tail-Call Optimization (TCO, `HSB_WK_TAIL_SELF = 26`):** For user functions with `ac >= 1` (never 0-arg memoized functions), self-recursive calls in tail position (including inside nested `HSA_ND_SEL` / bilingual `यदि...तर्हि...अन्यथा` branches) evaluate arguments onto the stack, overwrite parameter slots `[rbp+16 .. rbp+16+8*(k-1)]`, reset `rsp = rbp`, and branch directly to the function body entry (`jmp rel32`) with $O(1)$ stack (`sum_tail(1000000, 0) == 500000500000` in `2 ms`).
  - **Exact Power-of-2 Constant `div` & `mod` Strength Reduction (`HSB_WK_DIV_POW2 = 27`, `HSB_WK_MOD_POW2 = 28`):** For RHS literal $2^k$ ($k \in 1..28$), emits Tag-0 inline `sar rax, k; and rax, -4` (exact floor division for positive and negative Tag-0 ints) and `and rax, (2^k - 1)*4` (exact non-negative remainder), falling back cleanly to `HSB_LB_DIV`/`HSB_LB_MOD` for non-Tag-0 operands.
  - Inline x86-64 Tag-0 integer fast paths (`+`, `-`, `*`, `<`, `<=`, `>`, `>=`, `==`, `!=`, unary `-`, `zero`, `abs`, `min`, `max` with exact `jo`/tag slow fallbacks), Tag-0 fast-skip before `DEREF_CELL`, fused comparison branches (`HSB_WK_CMP_JF = 24`), RHS small-int no-push/pop fusion (`HSB_WK_EMIT_BIN_I = 23`), constant-index `at` fusion (`HSB_WK_EMIT_AT_I = 25`), zero-prologue 2-element `HSB_ML_FAST2` (`__hny_mklist`), and zero-prologue Tag-1 list `HSB_AT_FAST` (`__hny_at`).
- **Tagged 64-bit `HNY64` ABI (81 routines `#1`–`#81`; `r13` = zero-initialized `SYS_mmap` metadata & 0-arg constant memoization table `[heap_end, place_ctx_ptr, cache_sz, pool_ptr, slots...]`; `r14` = dynamically growable bump heap; `r15` = initial `_start` CLI stack; both `HSB_START_EXIT0` and `HSB_WALL_CODE` exit cleanly via `SYS_exit_group(0/3)`):**
  - `00` = signed 62-bit int (`v << 2`).
  - `01` = 8-byte-aligned heap List (`ptr + 1`).
  - `10` = 8-byte-aligned heap/static UTF-8 Text (`ptr + 2`, NUL-terminated; auto-promotes to `HE-NLM-02` base-256 BigInt in arithmetic).
  - `11` (`v0.7.0`–`v1.3.0` Tag-3 Extended Objects, `ptr = val - 3`, 8-byte aligned):
    - `kind = 1` **Arbitrary-Precision Exact Rationals & Continued Fractions** (`[1, num_tag, den_tag]`, canonical `den > 0`, `gcd(|num|, den) == 1`, `den == 1` normalizes directly back to Tag-0 Int or Tag-3 `kind=4` BigInt): `ratio`, `ratio_num`, `ratio_den`, `ratio ^ k`, `quotients`, `convergents`, mixed `BigInt op Ratio`.
    - `kind = 2` **Bare-Metal FIPS 180-4 SHA-256** (`[2, u8 hash[32]]`): `digest(txt)`.
    - `kind = 3` **1D Engine & Modular Ring Holdings** (`[3, u64 m, u64 w, cells[w]]`): `holding(ord, list)`, `holding_mod(m, list)`, `read`, `after` (including general 1D `rule(h) after T` enabling unmodified `lt_engine_clocks.hny` `le_day`/`le_mem_day`), `holding_jump`.
    - `kind = 4` **Arbitrary-Precision Exact BigInt** (`[4, i64 sign, u64 nlimbs, u64 limbs[nlimbs]]`): seamless promotion/auto-demotion, $O(N)$ power-of-2 shift fast path in `BIG_MUL`, `HE-NLM-02` Tag-2 Text promotion, `256^k` fast path, `bytes(val, n)`, `abs`/`min`/`max`/`gcd`/`lcm`/`text`/`read`/`length`, `#78` **`whole()`** arbitrary-precision CRT, `#79` **`sign(x)`** (Tag-0, BigInt, Ratio, HE-NLM-02 Text, element-wise 2D holding), `#80` **`divisors(n)`** (sorted Tag-1 list for `1 <= n <= 10^{12}` using 64 KiB stack scratch), and `#81` **`digital_root(n, base)`** (exact closed form for `n >= 0`, `2 <= base <= 10^6`, arbitrary-precision BigInt `n`).
    - `kind = 5` **Honey V1 Tuple** (`[5, u64 len, elems[len]]`, `v1.1.0`): returned by `until(...)` and multi-output `rule(...) after T`; ALWAYS positional on `at` (never assoc-map), matching `~/bin/hny` 100%.
    - `kind = 6` **2D Placed Holding** (`[6, block, w, h, p, k, m_tag, cells_tag[w*h]]`, `v1.1.0`–`v1.3.0`): `holding(square(2)|hexagonal(2), [w, h], init)`, `file(path, [w, h], offset)`, `read(h, p, k)`, Frobenius/Teichmüller `lift(h [, steps])`, `total(h)`, toroidal `h at [x, y]`, and `(rule(args...) after T)` (compile-time sound linearity analyzer `hsb_ast_is_linear` -> exact $O((N+1)^3 \log T)$ modular affine matrix jump up to $T = 10^{30}$ in `< 2 ms`, PLUS **persistent 7-worker `SYS_clone` (`0x00310F00`) + `SYS_futex` thread pool lazily initialized in `[r13+24]`** supporting ALL arities (`arity >= 1`, single-channel and multi-channel/mixed-scalar grids with `N >= 4096`, `h >= 8`), short spin + `FUTEX_WAIT_PRIVATE`/`FUTEX_WAKE_PRIVATE` synchronization, monotonic-escape-guarded worker bump-heap recycling across ticks/calls, and `SYS_exit_group(3)` worker-wall propagation!).
    - `kind = 7` **Shifted Cell View** (`[7, h_ptr, dx, dy]`, `v1.1.0`): returned by `along(u, d)` (arbitrary nesting) and auto-dereferenced during place-rule evaluation via `[r13+8]` place context; `here` returns `[x, y]`.
    - `kind = 8` **Staged Scalar** (`[8, val_tag, p, k, m_tag]`, `v1.1.0`): returned by `read(scalar, p, k)`, `lift(r [, steps])`, `zero(r)`, `total(staged_h)`, and `staged_h at [x, y]`; prints `<val> at the stage <p>^<k>`.
    - `kind = 9` **Block Descriptor** (`[9, block_id]`, `v1.1.0`): `square(2)` (`0`), `hexagonal(2)` (`1`).
- **81-Routine Single-Source Runtime (`HSB_LB_RT13_MAX = 81`, `length(HSB_R13_OFFS) == 82`):** Preserves `HSB_R6..R12_OFFS` and keeps `HSB_R9_LCM` last in `HSB_RT_BLOCK`, plus 64-bucket `ftab`/`ltbl`, balanced tree linker, and `17/17` `hsb_dispatch_v6`.
- **Six Sovereign Self-Hosted Pure-HoneySpeak Native Executables Covering ALL 15 Layers (`C1`–`C15` -> `out/`):**
  1. **Single-Source Self-Hosting Compiler (`C1+C5+C14+C15` + `progs/hsc_compile_cli.hny` -> `out/hsc_compile.elf`, `630,000 B`):** compiles itself via `S0 -> S1 -> S2 -> S3` with bit-exact fixed point `SHA-256(S2) == SHA-256(S3)` in `~263–272 ms` with **ZERO duplicate compiler code & ZERO `~/bin/hny` fallback**, powering **HoneySpeak `v2.0.0` native CLI**.
  2. **Unified Bare-Metal Silicon Compiler (`progs/hsc_silicon_cli.hny` + unmodified `C1..C12` -> `out/hsc_silicon.elf`, `152,168 B`):** compiled in `40 ms`, emits all 7 SPIR-V 1.3 shaders, all 14 bare-metal x86-64/AVX2/RISC-V ELFs, Verilog-2001 1D & 2D Hex RTL, Jump `.hny`, `rtl-equiv`, and 17-term Sanskrit `dispatch` (`0.5 ms`, `55.8×` faster) in `1–4 ms` — **36/36 checks 100% SHA-256 identical to `~/bin/hny`**!
  3. **Self-Hosted Native C13 Witness Compiler (`out/hsc_witness.elf`, `241,408 B`):** compiled from unmodified `C1 + C7 + C13` in `42 ms`, 100% SHA-256 byte-exact vs `~/bin/hny` across all `32/32` canonical families (`4.83×` faster).
  4. **Self-Hosted Native Graphify Builder (`progs/graphify.hny` -> `out/hsc_graphify.elf`, `91,752 B`):** compiled in `22 ms`, emits complete Graphify v1 JSON (`259` files, `25,294` nodes, `87,319` edges; `31.1×` faster than AWK+`jq`).
  5. **Self-Hosted Tree-Shaker (`progs/treeshaker.hny` -> `out/hsc_treeshake.elf`, `51,920 B`):** SHA-256 byte-exact vs AWK.
  6. **Self-Hosted Stepping Auditor (`progs/audit_stepping.hny` -> `out/hsc_audit_stepping.elf`, `51,016 B`):** scans all ecosystem `.hny` files in `~44 ms` (`~150×` faster than AWK).

---

## 4. `v1.4.0` Four-Pillar Sovereign Layers (`C16`–`C19`, `85`-Routine Arena Runtime, `10/10` ELFs & `17`-Tool MCP)

### Layer C16 — Bilingual Sanskrit Frontend, Canonical Lowerer & Source Diagnostics (`src/hsc_desugar.hny`, `hsd_` / `HSD_`)
- Depends ONLY on `C1 + C14` (`0` unlabelled `until()`). Compiled natively to **`out/hsc_desugar.elf` (`254,600 B`)** via `progs/hsc_desugar_cli.hny`.
- Performs balanced multi-line folding, capture-avoiding `स्थापय x = e1 अन्तः e2` / `sthāpaya x = e1 antaḥ e2` / `let x = e1 in e2` local bindings, nested `यदि...तर्हि...अन्यथा` conditionals, 13 Sanskrit builtin aliases (`सम्पूर्णम्`..`अधिकतमम्`), `उपयोगः`/`upayogaḥ`/`use` import extraction (`hsd_extract_imports`), `Deva == IAST` canonical Honey V1 emission, and bilingual `file:line:col` caret diagnostics (`E001–E007`, `W008–W009`).

### Layer C17 — Unified General-AST Silicon Backend (`src/hsc_unified_silicon.hny`, `hsu_` / `HSU_`)
- Depends ONLY on `C1 + C4 + C5 + C6 + C14` (`0` unlabelled `until()`). Compiled natively to **`out/hsc_unified_silicon.elf` (`301,584 B`)** via `progs/hsc_unified_silicon_cli.hny`.
- Lowers arbitrary `C14` AST holding/rule functions (`+ - * div mod cmp select along here`, helper inlining up to depth `8`) into a flat SSA middle IR (`HSU_IR`) and directly emits:
  1. Khronos **SPIR-V 1.3** GPU compute shaders (`hsu_emit_spirv`, `hsv_verify_spv=1`),
  2. Live executable **256-bit AVX2 8-lane SIMD x86-64 ELF-64** binaries (`hsu_emit_avx2_elf`, verified bit-exact on CPU vs `~/bin/hny`),
  3. Synthesizable 1-cycle **Verilog-2001** systolic RTL (`hsu_emit_verilog`).

### Layer C18 — Persistent Native Runtime, Turn-Scoped Arena & `C14` AST Optimizer (`src/hsc_runtime_talk.hny`, `hsr_` / `HSR_`)
- Depends ONLY on `C1 + C5 + C14` (`0` unlabelled `until()`). Placed immediately before `C15` in `libs.list` so `C15` embeds its emitters directly (`85`-routine `HNY64 v1.4.0` Arena Runtime: `#1` `hsr_emit_arena_alloc(268435456)`, `#82..#85` `arena_mark`/`arena_reset`/`arena_used`/`talk_frame` with `SYS_munmap` overflow reclamation, `r13` control slots `[r13+32..104]`, 0-arg memo base shifted `32 -> 112`, intrinsics `50..52`).
- Wires sound `C14` AST optimizer `hsr_opt_prog` into `hsb_compile_program` (constant folding, algebraic identities preserving side-effects/`HE-NLM-02`/walls, dead-branch pruning, safe leaf inlining preserving `rule after k` LHS calls).
- Compiled natively via `progs/hsc_talk_demo.hny` -> **`out/hsc_talk_builder.elf` (`248,552 B`)**, emitting live bare-metal `--talk` (`LENGTH KIND\n<payload>0 end\n`) server ELFs running `2,000` turns / `1.22 GiB` allocated at dead-flat `544 kB` `VmRSS` (`1.93 µs/turn`).

### Layer C19 — Full Honey V1 Semantic & Epistemic Sovereignty (`src/hsc_epistemic_engine.hny`, `hsq_` / `HSQ_`)
- Depends ONLY on `C1 + C14` (`0` unlabelled `until()`). Compiled natively via `progs/hsc_check_cli.hny` -> **`out/hsc_check.elf` (`221,928 B`)**.
- Achieves `100%` `~/bin/hny` parity on quasicrystal blocks/rotations (`square`..`twelve`, `block(n, c)`, ramified indices, `HE-TWO-01` walls), deterministic 12-base Miller-Rabin primes (`is_prime`, `primes`, `factors`), `turn`/`order`/`whole_trace`, declarative `know` CRT + choices + conflict witnesses, `23/23` ring orders, `16/16` `crystal`/`walls(w)`, 6-standing epistemic laws, and bare-metal `--orders N` shuffled order-independence verification.

### Layer C20 — Native Epistemic, Quasicrystal & Number-Theory x86-64 Codegen (`src/hsc_epistemic_native.hny`, `hsqn_` / `HSQN_`, `v1.5.0`)
- Depends ONLY on `C1 + C5 + C14` (`0` unlabelled `until()`). Embedded directly into `C15` (`HSB_R15_BLK_EPIST`, `HSB_R15_OFFS`, intrinsics `53..66`) bringing `HNY64` to **95 bare-metal routines (`#1..#95`)**:
  - `#86 __hny_is_prime`, `#87 __hny_primes`, `#88 __hny_factors`, `#89 __hny_mod_order` (12-base deterministic 64-bit Miller-Rabin + 128-bit hardware `mul; div`).
  - `#90 __hny_block_mk`, `#91 __hny_block_rank`, `#92 __hny_block_index`, `#93 __hny_block_rotations` (all 6 named blocks `square`..`twelve` + general `block(3..120, c)` with `HE-TWO-01` ramified walls exiting `3`).
  - `#94 __hny_know_solve` (exact pairwise CRT solver returning `[1, val, 1]`, `[2, R, M]`, or `[3, g, m1, r1, m2, r2]` conflict witness) and `#95 __hny_crystal_check` (16/16 crystal/walls validator).
  - Order-independent declarative lowerer `hsqn_lower_decl` auto-lowering top-level `number`/`know`/`crystal`/`plant` files into native compiled ELFs.

### Eleven Sovereign Bare-Metal ELFs & 17-Tool Zero-Python MCP Server (`mcp_server.sh`)
- `build-all --verify` produces all **11/11** sovereign bare-metal x86-64 ELFs (`out/hsc_{compile,talk_compile,silicon,treeshake,audit_stepping,witness,graphify,desugar,unified_silicon,talk_builder,check}.elf`), with true single-source `S2 == S3` fixed point on `C1+C5+C14+C18+C20+C15+progs/hsc_compile_cli.hny` (`813,432 B`, `~1.15 s`, SHA-256 `b683a52b716629e4b68a15ecc228b735b5475de5af29feb4778d0c9b1565433f`), C16 recursive `उपयोगः`/`use` module linker (`E010`/`E011`/`E012`), and C18 general compiled persistent `--talk` server compiler (`50,000` qps Sanskrit Sandhi at dead-flat `140 kB` `VmRSS`).
- `mcp_server.sh` exposes all **17** zero-Python JSON-RPC 2.0 MCP tools (`hsc_compile` incl. `resolve` & `talk`, `hsc_dispatch`, `hsc_compile_witness`, `hsc_parse`, `hsc_treeshake`, `hsc_jump`, `hsc_spirv`, `hsc_silicon`, `hsc_netlist`, `hsc_gate`, `hsc_self_host`, `hsc_audit_stepping`, `hsc_graphify`, `hsc_desugar` incl. `resolve`, `hsc_silicon_ast`, `hsc_talk_build` incl. `src`, `hsc_check`).
