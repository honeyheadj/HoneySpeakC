# Prediction Sheet 21 — Native x86-64 Compilation of Unmodified HoneySpeak Layer 1–2 Sanskrit Phonetics, Sandhi & Anuṣṭubh Meter

- **Date (UTC):** 2026-12-28
- **Target:** Compiling REAL unmodified HoneySpeak libraries (`honeyspeak/src/unified/core.hny`, `native_sound_agent.hny`, `snd_pcm_dict.hny`) tree-shaken by HoneySpeakC and compiled via `C14+C15 v0.6.0` into standalone bare-metal Linux x86-64 ELF-64 binaries.
- **Hard Constraint:** ZERO hand-rewritten assembly or C/Rust re-implementations of Sanskrit rules; the exact `.hny` definitions from `AGDEV/honeyspeak/src/unified/{core,native_sound_agent,snd_pcm_dict}.hny` are tree-shaken and compiled directly by `C14+C15`.

## Falsifiable Pre-Run Predictions

1. **Standalone Native External Sandhi ELF (`fromany` + `jn` + `todeva` + `toiast`):**
   - Tree-shaken directly from `honeyspeak/src/unified/core.hny` (zero `until()` needed) and compiled to a standalone x86-64 ELF-64 binary accepting CLI words `arg_str(1)` and `arg_str(2)`.
   - Live CPU execution matches `~/bin/hny` **bit-for-bit** on Devanagari AND IAST across all Pāṇinian sandhi families:
     - `इति` + `अपि` == `iti` + `api` -> `इत्यपि` / `ityapi` (yaṇ-sandhi 6.1.77)
     - `महा` + `ईशः` == `mahā` + `īśaḥ` -> `महेशः` / `maheśaḥ` (guṇa 6.1.87)
     - `तत्` + `च` == `tat` + `ca` -> `तच् च` / `tac ca` (ścutva 8.4.40)
     - `रामः` + `गच्छति` == `rāmaḥ` + `gacchati` -> `रामो गच्छति` / `rāmo gacchati` (visarga-utva 6.1.114)
     - `धर्मम्` + `चर` == `dharmam` + `cara` -> `धर्मं चर` / `dharmaṃ cara` (anusvāra 8.3.23)
   - Native binary executes in `< 5 ms` per invocation with zero `~/bin/hny` dependency.

2. **Standalone Native Anuṣṭubh Śloka Meter & Prosody ELF (`nsa_sounds` + `nsa_chandas_pattern` + `sd_anustubh_count/ok/wall`):**
   - Tree-shaken directly from `core.hny` + `native_sound_agent.hny` + `snd_pcm_dict.hny` and compiled via `--allow-until` to a standalone x86-64 ELF-64 binary.
   - On Bhagavad Gītā 1.1 (`"धर्मक्षेत्रे कुरुक्षेत्रे समवेता युयुत्सवः"` AND `"dharmakṣetre kurukṣetre samavetā yuyutsavaḥ"`):
     - Both scripts produce identical output matching `~/bin/hny` bit-for-bit: `count=16`, `ok=1`, `wall=0`, `pattern=GGGGGLGGLGGLGLGG`.
   - Planted fault (short/broken verse `"धर्मक्षेत्रे कुरुक्षेत्रे"`):
     - Native ELF refuses cadence/length with `ok=0`, `wall=1` (`count=8`), matching `~/bin/hny` bit-for-bit.

3. **Planted Oversize Wall Check (`chk64`):**
   - Passing a `> 64`-byte word to compiled `fromiast` triggers `[0] at 1` wall and exits non-zero (`3`), never silently truncating.
