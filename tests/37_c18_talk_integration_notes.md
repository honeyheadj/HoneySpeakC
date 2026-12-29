# Integration Notes 37: Wiring General Compiled `--talk` Persistent Daemon Engine into `C15`, `honeyspeakc.sh`, `honeyspeak.sh` & `mcp_server.sh`

**Author:** Track 2B (C18 General `--talk` Persistent Daemon Engineer)  
**Date:** 2026-12-28  
**Delivered Pure-HoneySpeak Components:**
- `src/hsc_runtime_talk.hny` (Section 6, `HSR_GEN_TALK_VERSION = "v1.5.0"`, `hsr_parse_talk_program`, `hsr_fdef_prewarm_safe`, `hsr_emit_fntab_bin`, `hsr_emit_gen_talk_engine`, `hsr_verify_gen_engine_link`, `hsr_verify_gen_talk_elf`)
- `progs/hsc_talk_compile_cli.hny` (standalone pure-HoneySpeak general `--talk` compiler driver over unmodified `C1 + C5 + C14 + C18 + C15`, strict `htc_talk_`/`HTC_TALK_` prefix)
- `tests/t33_c18_general_talk_server.hny` (Law L1 `--orders 12 --assert-pass` on BOTH minimal deps `C1+C5+C14+C18` AND `--libs 19`)

---

## 1. Exact `C15` (`src/hsc_native_x86.hny`) Patch (Optional Direct API + Optional Wall-Catch Hook)

### 1A. Expose `hsb_compile_talk_program` directly in `src/hsc_native_x86.hny`
Right after `hsb_compile_src(src)` (near line 3330 in `src/hsc_native_x86.hny`), you can expose the exact 10-line linker pipeline currently in `progs/hsc_talk_compile_cli.hny` so `out/hsc_compile.elf` itself supports `--talk` natively (zero duplicate runtime!):

```hny
-- General `--talk` persistent daemon ELF compiler (uses C18 Section 6 `hsr_emit_gen_talk_engine` + `hsr_emit_fntab_bin`)
hsb_tk_co_step(i, n, ltbl, rtb, acc) = [i + 1, n, ltbl, rtb, hsa_push(acc, (hsb_find_lbl_t(ltbl, rtb, HSB_LB_FN_BASE + i)) at [1])]
hsb_tk_co_done(i, n, ltbl, rtb, acc) = i >= n
-- choice hsb_tk_collect_offs: bounded walk collecting compiled function offsets for talk dispatch table
hsb_tk_collect_offs(n, ltbl, rtb) = hsa_rev(until(hsb_tk_co_step(0, n, ltbl, rtb, HSA_EMPTY), hsb_tk_co_done) at 4) -- choice hsb_tk_collect_offs: bounded walk collecting compiled function offsets for talk dispatch table
hsb_tk_wrap(ls_r, pad_b, ro_bin, fpad_b, fntab_bin) = [[0, HSI_EMPTY, ls_r at [4]], [1, hss_elf64_wrap(HSS_EM_X86_64, 0, HSS_X86_VADDR, hsi_cat6(hsb_fold_bins(ls_r at [1]), HSB_RT_BLOCK, pad_b, ro_bin, fpad_b, fntab_bin)), HSB_ERR_OK]] at [((ls_r at [4]) == HSB_ERR_OK)]
hsb_tk_link_ft(secs, rtb, pad_b, ro_bin, ltbl1, fs, fpad_n, tab_off) = hsb_tk_wrap(hsb_link_secs(secs, hsb_lt_put(ltbl1, HSR_GL_FNTAB, tab_off), rtb), pad_b, ro_bin, hsi_zeros(fpad_n), hsr_emit_fntab_bin(fs, hsb_tk_collect_offs(hsa_len(fs), ltbl1, rtb), tab_off))
hsb_tk_link_ro(secs, rtb, pad_b, ro, fs) = hsb_tk_link_ft(secs, rtb, pad_b, hsb_fold_bins(hsa_rev(ro at [1])), ro at [3], fs, (8 - ((ro at [2]) mod 8)) mod 8, (ro at [2]) + ((8 - ((ro at [2]) mod 8)) mod 8))
hsb_tk_link_pad(ef_r, rtb, pad_n, fs) = hsb_tk_link_ro(ef_r at [2], rtb, hsi_zeros(pad_n), hsb_emit_rodata((ef_r at [6]) at [0], rtb + hsi_len(HSB_RT_BLOCK) + pad_n, ef_r at [4]), fs)
hsb_tk_link_rt(ef_r, fs) = [[0, HSI_EMPTY, ef_r at [8]], hsb_tk_link_pad(ef_r, ef_r at [3], (8 - (((ef_r at [3]) + hsi_len(HSB_RT_BLOCK)) mod 8)) mod 8, fs)] at [((ef_r at [8]) == HSB_ERR_OK)]
hsb_compile_talk_fs(fs, prim_kb, rst_on) = hsb_tk_link_rt(hsb_emit_fns(fs, hsa_push(HSA_EMPTY, (hsr_emit_gen_talk_engine(hsa_len(fs), prim_kb, rst_on)) at [0]), (hsr_emit_gen_talk_engine(hsa_len(fs), prim_kb, rst_on)) at [1], hsb_lt_merge((hsr_emit_gen_talk_engine(hsa_len(fs), prim_kb, rst_on)) at [2], HSB_LTBL_EMPTY), HSB_LB_BR_BASE, [HSA_EMPTY, HSB_LB_STR_BASE], hsb_build_ftab(fs)), fs)
hsb_compile_talk_program_ex(pg, prim_kb, rst_on) = [[0, HSI_EMPTY, HSB_ERR_PARSE], hsb_compile_talk_fs(hsa_prog_funcs(hsr_opt_prog(pg)), prim_kb, rst_on)] at [hsa_prog_ok(pg)]
hsb_compile_talk_program(pg) = hsb_compile_talk_program_ex(pg, 1024, 1)
```

*(Note: `hsb_compile_talk_fs` can bind `eng = hsr_emit_gen_talk_engine(...)` once via a 1-line helper `hsb_compile_talk_eng(fs, ftab, eng)` exactly as in `progs/hsc_talk_compile_cli.hny` to avoid recomputing `eng` 3 times.)*

### 1B. Optional 4-Line Runtime Wall-Catch Hook for In-Turn Runtime Walls (`1 div 0`, OOB `at`, etc.)
Currently, bad commands, unknown functions, wrong arity, unterminated strings, bad arg syntax, and line overflow NEVER crash the server (they emit framed `wall` + `0 end\n` and continue). If a user's compiled function itself executes a runtime wall (`1 div 0` -> calls `#2 __hny_wall`), stock `HSB_R6_WALL` exits `3` (preserving 100% compatibility for batch ELFs).

To catch in-turn runtime walls cleanly inside `--talk` daemons WITHOUT changing normal ELF behavior:
1. Reserve 2 qwords at the end of `talk_ctx` (or in `r13` — e.g. shift `HSR_R13_MEMO_BASE` or store a wall-recovery pointer in `r13`? Better: check if `r13` has zero-init spare slot; `r13` offsets `0..111` are currently full, so either put a 2-qword trap pair at `[r13 + 112]` shifting memo base to `(idx+8)*16 = 128`, OR use a 4-instruction check on `[r13 + 8]`? No, `[r13+8]` is `place_ctx`! Easiest zero-ABI-change hook: shift `memo_base` from `112` to `128` (`(idx + 8) * 16`) so `[r13 + 112] = wall_jmp_rip` (0 for normal ELFs!) and `[r13 + 120] = wall_saved_rsp`).
2. In `HSB_R6_WALL` (4 instructions before `HSB_WALL_CODE`):
   - `mov rax, [r13 + 112]; test rax, rax; jz normal_exit3; mov rsp, [r13 + 120]; jmp rax`
3. In `hsr_gt_call_p4`: right before `call rax`, set `[r13 + 112] = lea HSR_GL_RUNTIME_WALL`, `[r13 + 120] = rbp`; clear `[r13 + 112] = 0` right after `call rax`. At `HSR_GL_RUNTIME_WALL`: restore `rbp = rsp`, `r12 = [rbp - 8]`, `pop rbp`, clear `[r13 + 112] = 0`, emit framed `RUNTIME_WALL` (`HSR_FK_WALL = 2`), jump to `HSR_GL_TURN_END` (which calls `arena_reset`!).
4. Normal batch ELFs always have `[r13 + 112] == 0`, so `HSB_R6_WALL` exits `3` 100% unchanged!

---

## 2. Wiring into `honeyspeakc.sh`

### 2A. Add `build-talk-compiler` (builds sovereign ELF `out/hsc_talk_compile.elf`)
```bash
cmd_build_talk_compiler() {
  local out_bin="$ROOT/out/hsc_talk_compile.elf" verify=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -o|--out) out_bin="${2:?missing path after $1}"; shift 2 ;;
      --verify) verify=1; shift ;;
      *) die "build-talk-compiler: unknown option $1" ;;
    esac
  done
  local tmpd; tmpd="$(make_tmpd hsc_btc)"
  cat "$ROOT/src/hsc_ir.hny" "$ROOT/src/hsc_silicon.hny" "$ROOT/src/hsc_ast_parser.hny" \
      "$ROOT/src/hsc_runtime_talk.hny" "$ROOT/src/hsc_native_x86.hny" \
      "$ROOT/progs/hsc_talk_compile_cli.hny" > "$tmpd/tc_raw.hny"
  run_treeshake_fast "$tmpd/tc_raw.hny" 'htc_talk_main' "$tmpd/tc_min.hny" "$tmpd/tc.st"
  sed -i '/^ask /d' "$tmpd/tc_min.hny"
  grep -E '^ask ' "$ROOT/progs/hsc_talk_compile_cli.hny" >> "$tmpd/tc_min.hny"
  cmd_compile "$tmpd/tc_min.hny" --allow-until --no-desugar -o "$out_bin"
  if (( verify == 1 )); then
    printf 'TBL = [10, 20, 30]\nadd2(a, b) = a + b\n' > "$tmpd/t.hny"
    "$out_bin" "$tmpd/t.hny" "$tmpd/t_srv.elf" 1 1024 1 >/dev/null
    chmod +x "$tmpd/t_srv.elf"
    local out
    out="$(printf 'PING\nCALL TBL\nCALL add2 -42 100\nSTATS\nQUIT\n' | "$tmpd/t_srv.elf")"
    grep -q 'PONG0 end' <<< "$out" && grep -q '\[10, 20, 30\]0 end' <<< "$out" && grep -q '580 end' <<< "$out" \
      || die "build-talk-compiler: verify failed: $out"
    printf 'TALK_COMPILER_SELF_HOST_OK: bin=%s bytes=%s\n' "$out_bin" "$(stat -c '%s' "$out_bin")"
  fi
}
```

### 2B. Add `--talk` Flag to `cmd_compile` in `honeyspeakc.sh`
In `cmd_compile`:
1. Parse `--talk` (`talk_mode=1`) and optional `--prim-kb <KB>` (`prim_kb=1024`).
2. After optional C16 desugaring produces `$in_file`:
   ```bash
   if (( talk_mode == 1 )); then
     local tcbin="${HSC_TALK_COMPILE_BIN:-$ROOT/out/hsc_talk_compile.elf}"
     [[ -x "$tcbin" ]] || cmd_build_talk_compiler >/dev/null
     "$tcbin" "$in_file" "$out_elf" "$allow_until" "$prim_kb" 1
     chmod +x "$out_elf"
     return 0
   fi
   ```
3. Also add `cmd_build_talk_compiler` to `cmd_build_all` (or replace `out/hsc_talk_builder.elf` / keep both for 100% backward compatibility).

---

## 3. Wiring into `honeyspeak.sh`

In `/home/kingchipo/AGDEV/honeyspeak/honeyspeak.sh`:
1. Add `./honeyspeak.sh compile <file.hny> --talk -o <out_server.elf>` forwarding directly to `"$HSC_ROOT/honeyspeakc.sh" compile "$file" --talk -o "$out"`.
2. Add a pre-compiled persistent Sanskrit daemon (`out/hs_talk_daemon.elf`, built from tree-shaken `hs_sandhi`, `hs_sandhi_iast`, `sd_anustubh_ok`, `paricaya_any`, etc.) so `./honeyspeak.sh talk --native` runs an interactive persistent flat-RAM Sanskrit REPL/coprocess at `~20 µs/turn` (`140 kB` `VmRSS`) instead of spawning a fresh process per query!

---

## 4. Wiring into `mcp_server.sh`

In `/home/kingchipo/AGDEV/honeyspeakc/mcp_server.sh`:
1. Extend `hsc_compile` schema with optional `"talk": { "type": "boolean" }` -> forwards `--talk` to `honeyspeakc.sh compile`!
2. Extend `hsc_talk_build` schema with optional `"src"` (HoneySpeak source string or `.hny` file path), `"allow_until"`, and `"prim_kb"`:
   - When `"src"` is omitted: keep existing demo behavior (`out/hsc_talk_builder.elf`, 100% backward compatible!).
   - When `"src"` is provided: compile that arbitrary `.hny` source/file via `honeyspeakc.sh compile <src> --talk -o <out>` (or `out/hsc_talk_compile.elf`)!

---

## 5. Wire Protocol Reference (for Clients & Tests)

- **Transport:** Line-oriented commands on `stdin` (`fd=0`, up to `65,535 B`/line, 64 KiB buffered `SYS_read`); exact Honey V1 framed replies on `stdout` (`fd=1`, `<len> <kind>\n<payload>0 end\n` via `#85 __hny_talk_frame`).
- **Commands:**
  - `PING` -> `4 value\nPONG0 end\n`
  - `QUIT` (or EOF) -> `3 value\nBYE0 end\n`, clean exit `0`
  - `LIST` -> `<len> value\n<fn0>/<arity0>\n<fn1>/<arity1>\n...0 end\n`
  - `STATS` -> `<len> value\nturns=<T> arena_used=<U> arena_resets=<R> peak_bytes=<P> cum_bytes=<C> spills=<S> munmaps=<M>\n0 end\n`
  - `CALL <fn> [arg1] [arg2] ...` (or shorthand `<fn> [arg1] ...`):
    - Decimal integers (incl. negative & >18-digit arbitrary-precision BigInts!) -> Tag-0 signed 62-bit int / Tag-3 `kind=4` BigInt
    - Quoted UTF-8 strings (`"इति"`, `"Hello World"`, `""`) -> Tag-2 heap Text (turn-arena allocated, reclaimed on `arena_reset`)
    - Unquoted non-integer tokens (`इति`, `अपि`, `mahā`) -> Tag-2 heap Text
    - Return formatter (`HSR_GL_FMT_VAL`) supports ALL `HNY64` types: Tag-0 Int, Tag-1 nested Lists, Tag-2 UTF-8 Text, Tag-3 Ratio, SHA-256 Digest, 1D Holding, arbitrary-precision BigInt, Tuple, Placed 2D Holding, and Staged Scalar!
    - Errors (`UNKNOWN_FUNCTION`, `ARITY_MISMATCH`, `UNTERMINATED_STRING`, `BAD_CALL_SYNTAX`, `TOO_MANY_ARGS`, `BAD_ARG_SYNTAX`, `LINE_OVERFLOW`) reply `<len> wall\n<reason>0 end\n` and keep the server alive!
