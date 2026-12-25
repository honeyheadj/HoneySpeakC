# Pre-Run Prediction Sheet — Test 02 (`t02_treeshake.hny`)

**Library under test:** `src/hsc_treeshake.hny` (C2 — Bilingual Sanskrit Front-End & Z/2 Doubling Tree-Shaker)  
**Law L1 Target:** `--standalone --extra src/hsc_ir.hny --extra src/hsc_treeshake.hny --orders 12 --assert-pass` AND zero slow stepping (`Nothing stepped.` / `at once (in the slots)`)  
**Sealed BEFORE first execution.**

## Predictions
1. `T02_BILINGUAL_FRONTEND_PASS == 1`:
   - `HST_VERSION == "v0.1.0"`, `length(HST_TERMS_DEVA) == 7`, `length(HST_TERMS_IAST) == 7`, `hst_bilingual_all_ok == 1`.
   - All 7 Devanagari & IAST compiler terms map identically to `0..6`:
     - `"मधुवाक्संकलकः"` == `"madhuvāksaṃkalakaḥ"` -> `0` (`"honeyspeakc"`)
     - `"संकलकः"` == `"saṃkalakaḥ"` -> `1` (`"master"`)
     - `"वृक्षशोधनम्"` == `"vṛkṣaśodhanam"` -> `2` (`"treeshake"`)
     - `"लङ्घनम्"` == `"laṅghanam"` -> `3` (`"jump_lower"`)
     - `"कणकूटः"` == `"kaṇakūṭaḥ"` -> `4` (`"spirv"`)
     - `"शिलायन्त्रम्"` == `"śilāyantram"` -> `5` (`"silicon"`)
     - `"परिपथजालम्"` == `"paripathajālam"` -> `6` (`"netlist"`)
   - Planted fault: unknown words (`"अज्ञातम्"`, `"unknown"`, `""`) map to `0 - 1`, and out-of-range IDs map to `"unknown"`.
2. `T02_BITMASK_MATRIX_SQUARING_PASS == 1`:
   - Closed-form `hst_bor16`, `hst_band16`, and `hst_popcount16` match exact bit-parallel arithmetic with ZERO `until`.
   - On a 16-node longest-path chain `0 -> 1 -> ... -> 15` (length 15), 4-round matrix squaring `hst_reach_16` computes exact transitive closure: from root `0` (`1`) -> `65535` (16/16), from root `8` (`256`) -> `65280` (8/16, `50%` pruned), from sink `15` (`32768`) -> `32768` (1/16, `93%` pruned).
   - On a graph with a 3-cycle `0 -> 1 -> 2 -> 0` and disconnected component `3 -> 4`, `hst_reach_16` isolates `{0, 1, 2}` (`7`) from `{3, 4}` (`24`), and empty root `0` yields `0`.
   - Planted fault: severing edge `7 -> 8` on the 16-node chain drops reachability from node `0` from `65535` to `255` (`{0..7}` only).
3. `T02_SELF_HOSTING_CLOSURE_PASS == 1`:
   - `HST_SELF_GRAPH` exact minimal layer closures:
     - `HSI_TGT_SHAKE` (`2`) -> `3` (`{C1, C2}`, 2/6 layers, `66%` pruned)
     - `HSI_TGT_JUMP` (`3`) -> `5` (`{C1, C3}`, 2/6 layers, `66%` pruned)
     - `HSI_TGT_SPIRV` (`4`) -> `9` (`{C1, C4}`, 2/6 layers, `66%` pruned)
     - `HSI_TGT_SILICON` (`5`) -> `17` (`{C1, C5}`, 2/6 layers, `66%` pruned)
     - `HSI_TGT_NETLIST` (`6`), `HSI_TGT_MASTER` (`1`), `HSI_TGT_SELF` (`0`) -> `63` (`{C1..C6}`, 6/6 layers, `0%` pruned)
   - Bilingual word closures (`hst_self_closure_word`) agree identically across Devanagari & IAST and return `0` on unknown words (planted fault).
4. `T02_PARALLEL_PLANE_STATS_PASS == 1`:
   - On a 24-byte stage-$2^8$ holding encoding `"f(x)=x+1\ng(y)=f(y)\nz=0\n "`, `hst_plane_stats(r)` returns `[3, 3, 3]` (3 newlines, 3 `=`, 3 `(`) in parallel `at once (in the slots)`.
5. `T02_ALL_PASS == 1` across `--orders 12` with `0 walls`, `0 choices`, and zero slow stepping.
