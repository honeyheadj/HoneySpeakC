# Phase 2 Coordinator Integration Notes — Layer `C18` (`src/hsc_runtime_talk.hny`) into `C15` (`src/hsc_native_x86.hny`)

- **Layer:** `C18` (`src/hsc_runtime_talk.hny`, `v1.4.0`, `वार्ताकोशः` / `vārtākośaḥ`)
- **Prefix:** `hsr_` / `HSR_` (`435` unique symbols, `0` collisions across all 15 `honeyspeakc` libs + all 46 `honeyspeak` libs)
- **Standalone Dependencies:** ONLY `C1` (`src/hsc_ir.hny`), `C5` (`src/hsc_silicon.hny`), and `C14` (`src/hsc_ast_parser.hny`). Zero dependency on `C15` (`hsb_`/`HSB_`), so `C18` can be placed in `libs.list` **immediately before `C15`** (so `C15` can directly call `hsr_opt_prog` and embed `hsr_emit_arena_*` / `hsr_emit_talk_frame`), OR after `C15` if called from a top-level driver.

---

## 1. Unified `r13` Control-Block Slot Map (Exact Byte Offsets)

All new `C18` Arena Control Block fields occupy `[r13 + 32 .. r13 + 111]` (80 bytes = 10 qwords, every offset `<= 104` fits in 1-byte signed `disp8`!):

| Offset | Constant (`C18`) | Owner | Width | Meaning |
|---:|---|---|---:|---|
| `[r13 + 0]` | `HSR_R13_OFF_HEAP_END` | `C15` (existing) | 8 B | Exclusive upper bound of active heap slab (`r13 + 256 MiB` initially) |
| `[r13 + 8]` | `HSR_R13_OFF_PLACE_CTX` | `C15` (existing) | 8 B | Active 2D holding place context `{x, y}` (`0` outside place rules) |
| `[r13 + 16]` | `HSR_R13_OFF_CACHE_SZ` | `C15` (existing) | 8 B | Header + 0-arg memoization region size (`>= 65536`; heap starts at `r13 + cache_sz`) |
| `[r13 + 24]` | `HSR_R13_OFF_MT_POOL` | `C15` (existing) | 8 B | Lazy 7-worker `SYS_clone` + `SYS_futex` thread pool control block |
| `[r13 + 32]` | `HSR_R13_OFF_SLAB_HEAD` | **`C18` (new)** | 8 B | Singly-linked overflow `SYS_mmap` slab list head (`0` = primary slab only) |
| `[r13 + 40]` | `HSR_R13_OFF_MARK_PTR` | **`C18` (new)** | 8 B | Saved `r14` bump pointer at `arena_mark` |
| `[r13 + 48]` | `HSR_R13_OFF_MARK_END` | **`C18` (new)** | 8 B | Saved `[r13 + 0]` `heap_end` at `arena_mark` |
| `[r13 + 56]` | `HSR_R13_OFF_MARK_SLAB` | **`C18` (new)** | 8 B | Saved `[r13 + 32]` `slab_head` at `arena_mark` |
| `[r13 + 64]` | `HSR_R13_OFF_SPILL_BYTES` | **`C18` (new)** | 8 B | Exact byte tally from prior slabs consumed during the current turn |
| `[r13 + 72]` | `HSR_R13_OFF_RESETS` | **`C18` (new)** | 8 B | Total completed `arena_reset` count |
| `[r13 + 80]` | `HSR_R13_OFF_PEAK_BYTES` | **`C18` (new)** | 8 B | Peak single-turn live bytes ever observed |
| `[r13 + 88]` | `HSR_R13_OFF_CUM_BYTES` | **`C18` (new)** | 8 B | Cumulative bytes allocated across all completed turns |
| `[r13 + 96]` | `HSR_R13_OFF_SPILLS` | **`C18` (new)** | 8 B | Total overflow `SYS_mmap` slabs created |
| `[r13 + 104]` | `HSR_R13_OFF_MUNMAPS` | **`C18` (new)** | 8 B | Total overflow `SYS_munmap` slabs reclaimed (invariant: `== spills` after reset!) |
| `[r13 + 112..]` | `HSR_R13_MEMO_BASE` | `C15` (shifted) | `16 B / fn` | 0-arg memoization slots `(idx + 7) * 16` (`idx=0 -> 112`, `idx=1 -> 128`, ...) |

### Overflow Slab 24-Byte Header (`HSR_SLAB_HDR_SZ = 24`)
Every overflow slab allocated by `hsr_emit_arena_alloc` via Linux `SYS_mmap` stores a 24-byte header at its page-aligned base `S`, and hands out user objects starting at `S + 24` (8-byte aligned):
- `[S + 0]`  = `prev_slab` (previous `[r13 + 32]`)
- `[S + 8]`  = `slab_size` (exact byte length passed to `SYS_mmap` and later to `SYS_munmap`)
- `[S + 16]` = `prev_heap_end` (previous `[r13 + 0]`)

---

## 2. Reserved HNY64 Runtime Routine IDs (`#1` Upgrade + `#82..#85`)

All 5 emitted x86-64 byte streams in `src/hsc_runtime_talk.hny` are **100% position-independent (`0` external relocations)** and follow `C15`'s exact register ABI (`r13` control block, `r14` bump pointer, `rbx`/`rbp`/`r12`/`r13`/`r15` callee-saved):

| Routine ID | Constant (`C18`) | Emitter Function | Calling Convention (`HNY64` ABI) |
|---:|---|---|---|
| `#1` (upgrade) | `HSB_LB_ALLOC` | `hsr_emit_arena_alloc(slab_min)` | In: `rdi = raw bytes (>= 0)`; Out: `rax = 8-byte aligned ptr`; preserves `rcx,rdx,rsi,rdi,r8..r11,rbx,rbp,r12,r13,r15`. Drop-in replacement for `HSB_R6_ALLOC` (`src/hsc_native_x86.hny:L377`). Use `slab_min = 268435456` (256 MiB) for general builds or `65536`–`1048576` for tight `--talk` daemons. |
| `#82` | `HSR_LB_ARENA_MARK` | `hsr_emit_arena_mark` | In: none; Out: `rax = 0` (Tag-0). Saves `(r14, [r13+0], [r13+32])` -> `[r13+40..56]`, zeroes `[r13+64]`. |
| `#83` | `HSR_LB_ARENA_RESET` | `hsr_emit_arena_reset` (or `_raw`) | In: none; Out: `rax = reclaimed_bytes << 2` (Tag-0; `_raw` omits `<< 2`). Updates `[r13+80, 88]`, walks `[r13+32]` down to `[r13+56]` calling `SYS_munmap(rax=11, rdi=cur, rsi=sz)` (advancing `rbx=[rbx+0]` BEFORE syscall!), restores `(r14, [r13+0], [r13+32])`, increments `[r13+72, 104]`. |
| `#84` | `HSR_LB_ARENA_USED` | `hsr_emit_arena_used` (or `_raw`) | In: none; Out: `rax = live_bytes << 2` (Tag-0; `_raw` omits `<< 2`). Exact across primary + arbitrary overflow slabs. |
| `#85` | `HSR_LB_TALK_FRAME` | `hsr_emit_talk_frame` | In: `rdi = payload_ptr`, `rsi = payload_len`, `rdx = kind_code` (`0="value"`, `1="bytes"`, `2="wall"`, `3="end"`). Emits exact Honey V1 `<len> <kind>\n<payload>` (or `"0 end\n"` for `kind=3`) to `fd=1` using a 48-byte stack buffer (zero `r13` scratch dependency!). |

---

## 3. Exact 6-Point Drop-In Patch Plan for `C15` (`src/hsc_native_x86.hny`)

1. **`libs.list` ordering:** Insert `src/hsc_runtime_talk.hny` **before** `src/hsc_native_x86.hny` (safe: `C18` depends ONLY on `C1 + C5 + C14`!).
2. **Shift 0-arg memoization base from `32` to `112` (4 lines in `C15`):**
   - `src/hsc_native_x86.hny:L363`: `hsb_cache_sz(fn_cnt)`: change `(fn_cnt + 2) * 16` → `(fn_cnt + 7) * 16`.
   - `src/hsc_native_x86.hny:L3289-L3290`: `hsb_fn_pro`/`hsb_fn_epi`: change `(idx + 2) * 16` → `(idx + 7) * 16`.
   - `src/hsc_native_x86.hny:L2552` (`HSB_RA_MT_WRSB`): change worker memo refresh offset `32` → `112` (`HSR_R13_MEMO_BASE`) so worker thread refreshes NEVER overwrite the worker's own `[r13+32..104]` arena block!
   - `src/hsc_native_x86.hny:L2634` (`HSB_RA_MT_PMM2C`): copy `[main_r13 + 112 .. main_r13 + cache_sz]` into `w_r13 + 112` (instead of from `+ 16`), and write `[w_r13 + 16] = cache_sz` explicitly so worker `[w_r13 + 24 .. 104]` stays clean zero-initialized!
3. **Upgrade `#1 __hny_alloc`:**
   - Replace `HSB_R6_ALLOC` (`src/hsc_native_x86.hny:L377`) with `hsr_emit_arena_alloc(268435456)` (or `HSR_DEF_SLAB_MIN` for persistent daemons). Linux anonymous `SYS_mmap` in `hsb_start_init` already zero-initializes `[r13 + 32 .. 111]`.
4. **Append `#82..#85` to `HSB_RT_BLOCK` & `HSB_R14_OFFS`:**
   - Immediately after `HSB_R9_LCM` (`src/hsc_native_x86.hny:L2978-L2988`), concatenate `HSB_R14_BLK_ARENA = hsi_cat4(hsr_emit_arena_mark, hsr_emit_arena_reset, hsr_emit_arena_used, hsr_emit_talk_frame)`, extend `HSB_LB_RT14_MAX = 85`, and append the 4 offsets to `HSB_R14_OFFS` (length `86`).
5. **Memoization safety invariant for persistent `--talk` mode:**
   - **CRITICAL:** In a persistent `--talk` server compiled with `C15`, any 0-arg constant definition evaluated *before* `arena_mark` lives safely in the persistent region (`< mark_ptr`). If a 0-arg memo slot (`[r13 + 112 + 16*i]`) is populated lazily *during* a turn (`>= mark_ptr`) and holds a heap pointer (`(val & 3) != 0`), `arena_reset` would invalidate that pointer on the next turn.
   - **Clean Phase 2 rule:** Either (a) eagerly evaluate all 0-arg persistent constants once at server startup *before* entering the `--talk` turn loop (and before `arena_mark`), OR (b) clear any memo flag `[r13 + 112 + 16*i]` whose cached value has `(val & 3) != 0` and `(val & ~3) >= mark_ptr` during `--talk` turn reset. Option (a) is O(1) per turn (zero reset overhead!).
6. **Plug in `C14` AST Optimizer (`hsr_opt_prog`):**
   - At `src/hsc_native_x86.hny:L3328`:
     ```hny
     hsb_compile_program_raw(pg) = [[0, HSI_EMPTY, HSB_ERR_PARSE], hsb_compile_ast_ok(hsa_prog_funcs(pg), hsa_prog_asks(pg), hsb_build_ftab(hsa_prog_funcs(pg)))] at [hsa_prog_ok(pg)]
     hsb_compile_program(pg)     = hsb_compile_program_raw(hsr_opt_prog(pg))
     ```
   - Empirically verified end-to-end against unmodified `C15 v1.3.0`: `-63.5%` AST node reduction (`96 -> 35`), `-960 B` smaller x86-64 ELF (`32,720 B -> 31,760 B`), 100% bit-exact output parity, and strict division-by-zero wall preservation (`exit code 3`).

---

## 4. Verified Empirical Performance Summary (Pillar 3)

- **Bare-metal `--talk` ELF (`/tmp/hsc_p3_talk_server.elf`):** `3,141 B` (zero libc, `readelf -hl` & `objdump -D` clean, `VmRSS = 544 kB`, `VmSize = 1,192 kB` flat across 2,000 turns).
- **2,000-turn heavy mixed stress test (`500× ALLOC 2048` + `500× ALLOC 512` + `500× FIB 80` + `500× ADD`, `1,311,060,000 B` = `1.25 GiB` cumulative):**
  - `VmRSS`: `544 kB` at turn 10 → `544 kB` at turn 500 → `544 kB` at turn 1000 → `544 kB` at turn 1500 → `544 kB` at turn 2000 (`0 kB` drift!).
  - `STATS`: `turns=2000, arena_used=0, arena_resets=2000, peak_bytes=2097152, cum_bytes=1311060000, spills=500, munmaps=500`, `0/2000` errors.
  - Latency: `1.93 µs/turn` (`3.85 ms` for 2,000 compute turns); `109 µs/turn` pipelined / `157 µs/turn` interactive for 2,000 heavy 1.25 GiB memory-touch turns.
- **A/B leak control (`/tmp/hsc_p3_talk_leak.elf`, `reset_on=0`, 60 turns × `ALLOC 2048` = `120 MiB`):**
  - `VmRSS`: `10,276 kB` (turn 5) → `61,476 kB` (turn 30) → `122,916 kB` (turn 60), `spills=60, munmaps=0` (`226×` higher RSS in 60 turns vs flat `544 kB` over 2,000 turns with `C18` reclamation!).
