#!/usr/bin/env bash
# HoneySpeakC (`मधुवाक्संकलकः`) — Native Stdio MCP Server (JSON-RPC 2.0 NDJSON)
# 100% Pure HoneySpeak (`~/bin/hny`) + POSIX Bash + jq — ZERO Rust, ZERO C, ZERO Python, ZERO Node.js.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HSC_CLI="$ROOT/honeyspeakc.sh"
HSC_GATE="$ROOT/hsc_gate.sh"

HSC_VER="$(tr -d '[:space:]' < "$ROOT/VERSION" 2>/dev/null || echo '1.5.0')"

INSTRUCTIONS="HoneySpeakC v${HSC_VER} (मधुवाक्संकलकः, /home/kingchipo/AGDEV/honeyspeakc) is the 20-layer (C1-C20) sovereign single-source self-hosted 100% pure-HoneySpeak compiler (zero Rust/C/Python/JS, JUMPS & HOLDINGS ONLY, Nothing stepped.) backed by 11 self-hosted bare-metal Linux x86-64 executables covering ALL 20 layers with ZERO ~/bin/hny compilation dependency (~/bin/hny is strictly the independent Law-L1 --orders 12 referee): out/hsc_compile.elf (compiled directly from unmodified C1+C5+C14+C18+C20+C15 + progs/hsc_compile_cli.hny with ZERO duplicate compiler code, 95-routine HNY64 v1.5.0 Arena+Epistemic Runtime: #82..#85 turn-scoped arena_mark/arena_reset/arena_used/talk_frame + SYS_munmap reclamation, #86..#95 bare-metal 12-base Miller-Rabin is_prime/primes/factors/mod_order, all 6 quasicrystal blocks square..twelve + general block(n,c) + rank/index/rotations with HE-TWO-01 walls, know_solve CRT, crystal_check & declarative number/know/crystal lowering, sound C14 AST optimizer hsr_opt_prog, self-tail-call optimization TCO, exact pow2 div/mod strength reduction, persistent 7-worker multi-arity 2D placed holdings, bilingual यदि...तर्हि...अन्यथा + Sanskrit builtin aliases, BigInt ratio & whole() CRT, O(N^3 log T) matrix jumps to T=10^30, SHA-256(S2)==SHA-256(S3)), out/hsc_talk_compile.elf (general bare-metal persistent --talk server compiler for ANY HoneySpeak program/library at flat VmRSS), out/hsc_silicon.elf (unified native C1..C12 GPU/SIMD/RTL/Jump/Dispatch emitter), out/hsc_treeshake.elf, out/hsc_audit_stepping.elf (~150x faster than AWK), out/hsc_witness.elf (native C13 32-family witness compiler), out/hsc_graphify.elf (~31x faster canonical Graphify JSON builder), out/hsc_desugar.elf (C16 bilingual Sanskrit desugarer, recursive उपयोगः/use module linker with E010 cycle/E011 missing/E012 dup & file:line:col caret diagnostics), out/hsc_unified_silicon.elf (C17 general-AST SPIR-V 1.3 + live 256-bit AVX2 8-lane ELF + Verilog-2001 RTL), out/hsc_talk_builder.elf (C18 demo --talk builder), and out/hsc_check.elf (C19 bare-metal Honey V1 epistemic & --orders N verifier). All 17 tools run with ZERO Python/Rust/Node."

TOOLS_JSON='[
  {
    "name": "hsc_compile",
    "description": "C14 + C18 + C20 + C15 v1.5.0 Sovereign Single-Source Self-Hosted Native HoneySpeak-to-x86-64 HNY64 ELF-64 Compiler (0 Rust/C/LLVM/Assembler/Python, ZERO ~/bin/hny fallback, 95-routine runtime): supports optional C16 --resolve recursive उपयोगः/use module linking, C20 bare-metal quasicrystals/primes/know_solve/crystal_check + declarative number/know/crystal lowering, C18 --talk persistent flat-RAM daemon compilation, and full unmodified Layers 1-12 compilation.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "src":         { "type": "string", "description": "HoneySpeak source code string OR absolute path to a .hny file." },
        "out":         { "type": "string", "description": "Output executable ELF-64 path." },
        "resolve":     { "type": "boolean", "description": "Recursively resolve and link उपयोगः/upayogaḥ/use modules via C16 before compiling." },
        "lib_dirs":    { "type": "array", "items": { "type": "string" }, "description": "Optional extra module search directories when resolve=true." },
        "talk":        { "type": "boolean", "description": "Compile into a persistent bare-metal flat-RAM --talk server ELF (C18 general daemon mode)." },
        "prim_kb":     { "type": "integer", "description": "Primary arena slab size in KB when talk=true (default 1024)." },
        "allow_until": { "type": "boolean", "description": "Allow unannotated until() loops when compiling verified upstream libraries (default false enforces -- choice annotations)." },
        "verify":      { "type": "boolean", "description": "Execute compiled binary and cross-check bit-exact stdout parity against ~/bin/hny --values." },
        "run":         { "type": "boolean", "description": "Execute the compiled native binary and include its stdout." },
        "args":        { "type": "array", "items": { "type": "string" }, "description": "Optional CLI arguments passed to the native executable when run=true or verify=true." }
      },
      "required": ["src", "out"]
    }
  },
  {
    "name": "hsc_dispatch",
    "description": "Bilingual Sanskrit compiler dispatch (17/17 Deva == IAST: मधुवाक्संकलकः..साक्ष्यसंकलकः + वाक्यविन्यासः/vākyavinyāsaḥ + यन्त्रसंकलकः/yantrasaṃkalakaḥ).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "term": { "type": "string", "description": "Devanagari or IAST compiler command term." }
      },
      "required": ["term"]
    }
  },
  {
    "name": "hsc_compile_witness",
    "description": "C13 v0.4.2 Native HoneySpeak Witness Compiler (साक्ष्यसंकलकः / sākṣyasaṃkalakaḥ, accelerated natively by self-hosted out/hsc_witness.elf): compiles Natural-Language HoneySpeak Witness statements (Devanagari OR IAST, bit-exact Deva == IAST, all 32 canonical families / 36 HoneySwarm kinds) directly into minimal standalone Law-L1 --orders 12 executable Honey V1 witnesses with zero unlabelled until().",
    "inputSchema": {
      "type": "object",
      "properties": {
        "src":      { "type": "string", "description": "Natural-Language HoneySpeak witness statement (Devanagari or IAST) or absolute path to an .hsk file." },
        "out":      { "type": "string", "description": "Optional output .hny file path." },
        "emit_hsk": { "type": "string", "description": "Optional output canonical bilingual .hsk file path." },
        "verify":   { "type": "boolean", "description": "Run Law L1 --standalone --orders 12 --assert-pass and stepping verification on the compiled witness." }
      },
      "required": ["src"]
    }
  },
  {
    "name": "hsc_parse",
    "description": "C7 Pure-HoneySpeak Source -> IR parser, zero-slow-stepping linearity classifier (flags unlabelled until()), and direct source compiler (emit=ir|classify|jump|spirv|verilog).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "src":  { "type": "string", "description": "HoneySpeak source rule or Sanskrit directive string." },
        "emit": { "type": "string", "enum": ["ir", "classify", "jump", "spirv", "verilog"], "description": "Output mode (default ir)." },
        "out":  { "type": "string", "description": "Optional output file path for jump/spirv/verilog." }
      },
      "required": ["src"]
    }
  },
  {
    "name": "hsc_treeshake",
    "description": "Tree-shake any multi-MiB .hny bundle (or set unify=true for the live 3-layer HoneySpeak+13-layer HoneySpeakC+HoneySwarm stack) down to the exact minimal reachable dependency closure (>99% stripped) with optional bit-exact hny verification.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "bundle": { "type": "string", "description": "Absolute path to input .hny bundle (omitted when unify=true)." },
        "unify":  { "type": "boolean", "description": "Tree-shake across the unified 3-layer stack (HoneySpeak + 13 HoneySpeakC + HoneySwarm)." },
        "expr":   { "type": "string", "description": "Entry HoneySpeak ask expression." },
        "out":    { "type": "string", "description": "Output .hny file path." },
        "verify": { "type": "boolean", "description": "Verify bit-exact output and timing vs full bundle." }
      },
      "required": ["expr", "out"]
    }
  },
  {
    "name": "hsc_jump",
    "description": "Lower canonical IR (kind 1=stencil, 2=affine, 3=gate, 4=cbj) or mode=crt|hex|steel-bar into standalone jump-only O(log T) Honey V1 .hny (Nothing stepped.).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "mode":  { "type": "string", "enum": ["ir", "crt", "hex", "steel-bar"], "description": "Default ir." },
        "kind":  { "type": "integer", "description": "1=stencil, 2=affine, 3=gate, 4=cbj" },
        "w":     { "type": "integer" },
        "h":     { "type": "integer" },
        "m":     { "type": "integer" },
        "ticks": { "type": "integer" },
        "c0":    { "type": "integer" },
        "cr":    { "type": "integer" },
        "cl":    { "type": "integer" },
        "cn":    { "type": "integer" },
        "bias":  { "type": "integer" },
        "seed":  { "type": "integer" },
        "n":     { "type": "integer", "description": "Even integer 4..2048 for steel-bar." },
        "out":   { "type": "string", "description": "Optional output .hny file path." }
      }
    }
  },
  {
    "name": "hsc_spirv",
    "description": "Emit a raw SPIR-V 1.3 GPU compute shader binary (.spv) directly from pure HoneySpeak bytes(n, k): mode=1d (default), crt (2-clock parallel), hex (2D 6-neighbor LocalSize 8x8x1), cpe (HE-CPE-01 period-13860), scout (C12 batch odd-candidate coprime-30 scout), or ico (C12 v0.5 icosahedral cut shader, 1332 B).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "mode":  { "type": "string", "enum": ["1d", "crt", "hex", "cpe", "scout", "ico"] },
        "w":     { "type": "integer" },
        "h":     { "type": "integer" },
        "m":     { "type": "integer" },
        "p1":    { "type": "integer" },
        "p2":    { "type": "integer" },
        "c0":    { "type": "integer" },
        "cr":    { "type": "integer" },
        "cn":    { "type": "integer" },
        "bias":  { "type": "integer" },
        "delta": { "type": "integer" },
        "base":  { "type": "integer", "description": "Starting odd candidate for mode=scout." },
        "r_sq":  { "type": "integer", "description": "Squared cut radius R^2 for mode=ico (default 4)." },
        "kind":  { "type": "integer", "description": "1=stencil (default) or 3=zero choice gate (for mode=1d)" },
        "out":   { "type": "string", "description": "Output .spv path." }
      },
      "required": ["out"]
    }
  },
  {
    "name": "hsc_silicon",
    "description": "Emit a native silicon ELF-64 binary directly from pure HoneySpeak bytes(n, k): x86, avx2, riscv, crt-x86, pca31, wheel, judge, cpe-avx2 (HE-CPE-01 period-13860 AVX2), ew-x86 (HE-RMC-04 + HE-MSB-02), fermat-x86 (C12 batch Fermat base-2 scout), wheel-avx2 (C12 256-bit AVX2 coprime-30 pre-sieve), or C12 v0.5 topological scouts holo-x86 (264 B), snf-x86 (321 B), and ico-x86 (317 B).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "target": { "type": "string", "enum": ["x86", "avx2", "riscv", "crt-x86", "pca31", "wheel", "judge", "cpe-avx2", "ew-x86", "fermat-x86", "wheel-avx2", "holo-x86", "snf-x86", "ico-x86"] },
        "w":      { "type": "integer" },
        "m":      { "type": "integer" },
        "ticks":  { "type": "integer" },
        "c0":     { "type": "integer" },
        "bias":   { "type": "integer" },
        "seed":   { "type": "integer" },
        "base":   { "type": "integer", "description": "Starting candidate/index for fermat-x86, wheel-avx2, holo-x86, snf-x86, or ico-x86." },
        "count":  { "type": "integer", "description": "Batch size (1..256) for fermat-x86, holo-x86, snf-x86, or ico-x86." },
        "r_sq":   { "type": "integer", "description": "Squared cut radius R^2 for ico-x86 (default 4)." },
        "lanes":  { "type": "string", "description": "Comma-separated 8 u32 lanes for avx2." },
        "p1":     { "type": "integer" },
        "p2":     { "type": "integer" },
        "p3":     { "type": "integer" },
        "sq":     { "type": "integer" },
        "hex":    { "type": "integer" },
        "ten":    { "type": "integer" },
        "k":      { "type": "integer", "description": "Wheel index 5, 6, or 7." },
        "n":      { "type": "integer", "description": "Dirac fermion count N for ew-x86." },
        "m1":     { "type": "integer" },
        "r1":     { "type": "integer" },
        "m2":     { "type": "integer" },
        "r2":     { "type": "integer" },
        "q":      { "type": "integer" },
        "out":    { "type": "string", "description": "Output .elf path." }
      },
      "required": ["target", "out"]
    }
  },
  {
    "name": "hsc_netlist",
    "description": "Emit synthesizable Verilog-2001 1-cycle systolic hardware RTL (.v) for 1D holding (mode=1d) or 2D hexagonal mesh (mode=hex), or run cycle-accurate Verilog RTL equivalence proof (mode=rtl-equiv).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "mode":    { "type": "string", "enum": ["1d", "hex", "rtl-equiv"] },
        "w":       { "type": "integer" },
        "h":       { "type": "integer" },
        "m":       { "type": "integer" },
        "c0":      { "type": "integer" },
        "cr":      { "type": "integer" },
        "cl":      { "type": "integer" },
        "cn":      { "type": "integer" },
        "bias":    { "type": "integer" },
        "seed":    { "type": "integer" },
        "out":     { "type": "string", "description": "Optional output .v file path." },
        "summary": { "type": "boolean", "description": "Return JSON hardware resource summary instead of RTL." }
      }
    }
  },
  {
    "name": "hsc_gate",
    "description": "Run HoneySpeakC Law L1 --orders 12 verification gate (hsc_gate.sh) confirming 0 walls, 0 choices, and order invariance.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "file":        { "type": "string", "description": "Absolute path to .hny file." },
        "libs":        { "type": "integer", "description": "Number of HoneySpeakC layers (0..15, default 15)." },
        "standalone":  { "type": "boolean" },
        "pure_lib":    { "type": "boolean" },
        "orders":      { "type": "integer", "description": "Shuffled order count (default 12)." },
        "assert_pass": { "type": "boolean" }
      },
      "required": ["file"]
    }
  },
  {
    "name": "hsc_self_host",
    "description": "Run Stage 0 -> Stage 1 == Stage 2 SHA-256 self-hosting fixed-point verification on all 15 layers of HoneySpeakC.",
    "inputSchema": {
      "type": "object",
      "properties": {}
    }
  },
  {
    "name": "hsc_audit_stepping",
    "description": "Audit .hny libraries for unlabelled until() slow-stepping debt (accelerated ~150x by self-hosted native out/hsc_audit_stepping.elf) cross-checked by HoneySpeakC Layer C7 (hsp_classify_rule). Supports target path, ecosystem=true (3-layer scan), strict=true, and json=true.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "target":    { "type": "string", "description": "Optional directory or .hny file path (default honeyspeakc/src)." },
        "ecosystem": { "type": "boolean", "description": "Audit all 3 layers (honeyspeak read-only, honeyspeakc, HoneySwarm)." },
        "strict":    { "type": "boolean", "description": "Exit non-zero if any unlabelled until() is found." },
        "json":      { "type": "boolean", "description": "Emit structured JSON report." }
      }
    }
  },
  {
    "name": "hsc_graphify",
    "description": "Rebuild the unified zero-Python HoneySpeak + HoneySpeakC + HoneySwarm Graphify AST & symbol call graph (accelerated 31x by self-hosted pure-HoneySpeak native out/hsc_graphify.elf -> graphify-out/graph.json).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "out": { "type": "string", "description": "Optional output graph.json path (defaults to /home/kingchipo/AGDEV/honeyspeakc/graphify-out/graph.json)." }
      }
    }
  },
  {
    "name": "hsc_desugar",
    "description": "C16 Bilingual Sanskrit Language Frontend, Recursive Module Linker & Diagnostics (out/hsc_desugar.elf): lowers स्थापय/let local bindings, multi-line definitions, nested यदि...तर्हि...अन्यथा & 13 Sanskrit builtin aliases, recursively resolves & links उपयोगः/upayogaḥ/use modules (mode=resolve, with diamond deduplication, E010 circular import, E011 missing module, E012 duplicate symbol), or emits bilingual file:line:col caret diagnostics (E001-E012, W008-W009).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "src":      { "type": "string", "description": "HoneySpeak source string OR absolute path to a .hny file." },
        "mode":     { "type": "string", "enum": ["desugar", "resolve", "diag", "check-syntax", "imports"], "description": "Operation mode (default desugar)." },
        "lib_dirs": { "type": "array", "items": { "type": "string" }, "description": "Optional extra search directories when mode=resolve." },
        "out":      { "type": "string", "description": "Optional output file path for desugared/resolved canonical .hny." }
      },
      "required": ["src"]
    }
  },
  {
    "name": "hsc_silicon_ast",
    "description": "C17 Unified General-AST Silicon Backend (out/hsc_unified_silicon.elf): lowers arbitrary C14 AST holding/rule functions directly to Khronos SPIR-V 1.3 GPU shaders, live runnable 256-bit AVX2 8-lane SIMD x86-64 ELFs, or synthesizable Verilog-2001 RTL.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "src":    { "type": "string", "description": "HoneySpeak holding/rule source string OR absolute path to a .hny file." },
        "target": { "type": "string", "enum": ["avx2", "spirv", "verilog"], "description": "Silicon output target (default avx2)." },
        "out":    { "type": "string", "description": "Output binary/RTL file path." },
        "run":    { "type": "boolean", "description": "If target=avx2, execute the emitted bare-metal AVX2 ELF and report its stdout/exit." }
      },
      "required": ["src", "out"]
    }
  },
  {
    "name": "hsc_talk_build",
    "description": "C18 Persistent Native Arena & General --talk Server Builder: when src is provided, compiles ANY HoneySpeak program/library stack via out/hsc_talk_compile.elf into a persistent flat-RAM bare-metal --talk server ELF (pre-warmed 0-arg constants + turn-scoped arena_reset + SYS_munmap); when src is omitted, builds the benchmark --talk demo server ELF via out/hsc_talk_builder.elf.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "out":         { "type": "string", "description": "Output executable ELF-64 server path." },
        "src":         { "type": "string", "description": "Optional HoneySpeak source string OR absolute .hny path to compile into a general persistent --talk server." },
        "resolve":     { "type": "boolean", "description": "Recursively resolve उपयोगः/use imports before compiling when src is set." },
        "lib_dirs":    { "type": "array", "items": { "type": "string" }, "description": "Optional extra module search dirs when resolve=true." },
        "allow_until": { "type": "boolean", "description": "Allow unannotated until() loops when compiling verified libraries with src." },
        "prim_kb":     { "type": "integer", "description": "Primary arena slab size in KB when src is set (default 1024)." },
        "leak":        { "type": "boolean", "description": "Build A/B leak-control demo ELF without arena reset (when src is omitted)." }
      },
      "required": ["out"]
    }
  },
  {
    "name": "hsc_check",
    "description": "C19 Bare-Metal Honey V1 Semantic & Epistemic Sovereignty Verifier (out/hsc_check.elf): runs --orders N order-independence verification, declarative know CRT & conflict checks, crystal/walls checks, quasicrystal blocks (square..twelve), 12-base deterministic Miller-Rabin primes, and 6-standing epistemic law checks.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "mode":        { "type": "string", "enum": ["orders", "know", "crystal", "quasicrystal", "primes", "standing"], "description": "Verification mode (default orders)." },
        "src":         { "type": "string", "description": "HoneySpeak source string OR absolute path to a .hny file (for orders/know/crystal file modes)." },
        "orders":      { "type": "integer", "description": "Order count for mode=orders (default 12)." },
        "assert_pass": { "type": "boolean", "description": "Require strict PASS on every ask for mode=orders." },
        "allow_until": { "type": "boolean", "description": "Allow unannotated until() loops for mode=orders." },
        "args":        { "type": "array", "items": { "type": "string" }, "description": "Optional positional CLI arguments for numeric modes (e.g. [\"twelve\", \"2\"] for quasicrystal, [\"is\", \"1000000007\"] for primes, [\"promote\", \"4\", \"1\"] for standing)." }
      }
    }
  }
]'

reply_ok() {
  local id_json="$1" res_json="$2"
  jq -cn --argjson id "$id_json" --argjson res "$res_json" \
    '{jsonrpc:"2.0", id:$id, result:$res}'
}

reply_err() {
  local id_json="$1" code="$2" msg="$3"
  jq -cn --argjson id "$id_json" --argjson code "$code" --arg msg "$msg" \
    '{jsonrpc:"2.0", id:$id, error:{code:$code, message:$msg}}'
}

reply_tool() {
  local id_json="$1" is_err="$2" text="$3"
  if [[ "$is_err" == "true" ]]; then
    jq -cn --argjson id "$id_json" --arg t "$text" \
      '{jsonrpc:"2.0", id:$id, result:{content:[{type:"text", text:$t}], isError:true}}'
  else
    jq -cn --argjson id "$id_json" --arg t "$text" \
      '{jsonrpc:"2.0", id:$id, result:{content:[{type:"text", text:$t}]}}'
  fi
}

is_safe_int() { [[ "$1" =~ ^[0-9]+$ ]]; }
is_safe_path() { [[ -n "$1" && "$1" != *".."* && "$1" != *$'\n'* ]]; }

run_tool() {
  local id_json="$1" name="$2" args_json="$3"
  local out="" rc=0

  case "$name" in
    hsc_compile)
      local src outp ver dorun allowu dores dotalk primkb
      src="$(jq -r '.src // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      ver="$(jq -r '.verify // false' <<< "$args_json")"
      dorun="$(jq -r '.run // false' <<< "$args_json")"
      allowu="$(jq -r '.allow_until // false' <<< "$args_json")"
      dores="$(jq -r '.resolve // false' <<< "$args_json")"
      dotalk="$(jq -r '.talk // false' <<< "$args_json")"
      primkb="$(jq -r '.prim_kb // empty' <<< "$args_json")"
      [[ -n "$src" ]] || { reply_tool "$id_json" true "hsc_compile requires non-empty src"; return; }
      is_safe_path "$outp" || { reply_tool "$id_json" true "hsc_compile requires valid out path"; return; }
      local cmd=("$HSC_CLI" compile "$src" -o "$outp")
      [[ "$dores" == "true" ]] && cmd+=(--resolve)
      local -a ldirs=()
      mapfile -t ldirs < <(jq -r '(.lib_dirs // [])[]' <<< "$args_json")
      local ld
      for ld in "${ldirs[@]}"; do
        is_safe_path "$ld" || { reply_tool "$id_json" true "invalid lib_dir: $ld"; return; }
        cmd+=(--lib-dir "$ld")
      done
      [[ "$dotalk" == "true" ]] && cmd+=(--talk)
      [[ -n "$primkb" ]] && cmd+=(--prim-kb "$primkb")
      [[ "$allowu" == "true" ]] && cmd+=(--allow-until)
      [[ "$ver" == "true" ]] && cmd+=(--verify)
      [[ "$dorun" == "true" ]] && cmd+=(--run)
      local -a extra_args=()
      mapfile -t extra_args < <(jq -r '(.args // [])[]' <<< "$args_json")
      if (( ${#extra_args[@]} > 0 )); then
        cmd+=(-- "${extra_args[@]}")
      fi
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_dispatch)
      local term
      term="$(jq -r '.term // empty' <<< "$args_json")"
      [[ -n "$term" ]] || { reply_tool "$id_json" true "hsc_dispatch requires non-empty term"; return; }
      out="$("$HSC_CLI" dispatch "$term" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_compile_witness)
      local src outp hskp ver
      src="$(jq -r '.src // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      hskp="$(jq -r '.emit_hsk // empty' <<< "$args_json")"
      ver="$(jq -r '.verify // false' <<< "$args_json")"
      [[ -n "$src" ]] || { reply_tool "$id_json" true "hsc_compile_witness requires non-empty src"; return; }
      local cmd=("$HSC_CLI" compile-witness "$src")
      if [[ -n "$outp" ]]; then
        is_safe_path "$outp" || { reply_tool "$id_json" true "invalid out path"; return; }
        cmd+=(-o "$outp")
      fi
      if [[ -n "$hskp" ]]; then
        is_safe_path "$hskp" || { reply_tool "$id_json" true "invalid emit_hsk path"; return; }
        cmd+=(--emit-hsk "$hskp")
      fi
      [[ "$ver" == "true" ]] && cmd+=(--verify)
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_parse)
      local src emit outp
      src="$(jq -r '.src // empty' <<< "$args_json")"
      emit="$(jq -r '.emit // "ir"' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      [[ -n "$src" ]] || { reply_tool "$id_json" true "hsc_parse requires non-empty src"; return; }
      local cmd=("$HSC_CLI" parse "$src" --emit "$emit")
      if [[ -n "$outp" ]]; then
        is_safe_path "$outp" || { reply_tool "$id_json" true "invalid out path"; return; }
        cmd+=(-o "$outp")
      fi
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      if (( rc == 0 )) && [[ -n "$outp" && -f "$outp" ]]; then
        local sz sha
        sz="$(stat -c '%s' "$outp" 2>/dev/null || echo 0)"
        sha="$(sha256sum "$outp" | awk '{print $1}')"
        out="${out}${out:+$'\n'}PARSE_EMITTED: emit=$emit path=$outp bytes=$sz sha256=$sha"
      fi
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_treeshake)
      local bundle unify expr outp ver
      bundle="$(jq -r '.bundle // empty' <<< "$args_json")"
      unify="$(jq -r '.unify // false' <<< "$args_json")"
      expr="$(jq -r '.expr // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      ver="$(jq -r '.verify // false' <<< "$args_json")"
      if ! is_safe_path "$outp" || [[ -z "$expr" ]]; then
        reply_tool "$id_json" true "hsc_treeshake requires valid expr and out"
        return
      fi
      local cmd
      if [[ "$unify" == "true" ]]; then
        cmd=("$HSC_CLI" unify-shake "$expr" -o "$outp")
      else
        is_safe_path "$bundle" || { reply_tool "$id_json" true "hsc_treeshake requires valid bundle (or unify=true)"; return; }
        cmd=("$HSC_CLI" treeshake "$bundle" "$expr" -o "$outp")
      fi
      [[ "$ver" == "true" ]] && cmd+=(--verify)
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_jump)
      local mode kind w h m ticks c0 cr cl cn bias seed n outp
      mode="$(jq -r '.mode // "ir"' <<< "$args_json")"
      kind="$(jq -r '.kind // 1' <<< "$args_json")"
      w="$(jq -r '.w // empty' <<< "$args_json")"
      h="$(jq -r '.h // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      ticks="$(jq -r '.ticks // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      cr="$(jq -r '.cr // empty' <<< "$args_json")"
      cl="$(jq -r '.cl // empty' <<< "$args_json")"
      cn="$(jq -r '.cn // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      seed="$(jq -r '.seed // empty' <<< "$args_json")"
      n="$(jq -r '.n // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      local cmd=()
      case "$mode" in
        ir)
          cmd=("$HSC_CLI" jump --kind "$kind")
          [[ -n "$w" ]]     && cmd+=(--w "$w")
          [[ -n "$h" ]]     && cmd+=(--h "$h")
          [[ -n "$m" ]]     && cmd+=(--m "$m")
          [[ -n "$ticks" ]] && cmd+=(--ticks "$ticks")
          [[ -n "$c0" ]]    && cmd+=(--c0 "$c0")
          [[ -n "$cr" ]]    && cmd+=(--cr "$cr")
          [[ -n "$cl" ]]    && cmd+=(--cl "$cl")
          [[ -n "$bias" ]]  && cmd+=(--bias "$bias")
          [[ -n "$seed" ]]  && cmd+=(--seed "$seed")
          ;;
        crt)
          cmd=("$HSC_CLI" crt --target hny)
          [[ -n "$c0" ]]    && cmd+=(--a "$c0")
          [[ -n "$bias" ]]  && cmd+=(--b "$bias")
          [[ -n "$seed" ]]  && cmd+=(--seed "$seed")
          [[ -n "$ticks" ]] && cmd+=(--ticks "$ticks")
          ;;
        hex)
          cmd=("$HSC_CLI" hex --target hny)
          [[ -n "$w" ]]     && cmd+=(--w "$w")
          [[ -n "$h" ]]     && cmd+=(--h "$h")
          [[ -n "$m" ]]     && cmd+=(--m "$m")
          [[ -n "$ticks" ]] && cmd+=(--ticks "$ticks")
          [[ -n "$c0" ]]    && cmd+=(--c0 "$c0")
          [[ -n "$cn" ]]    && cmd+=(--cn "$cn")
          [[ -n "$seed" ]]  && cmd+=(--seed "$seed")
          ;;
        steel-bar)
          cmd=("$HSC_CLI" steel-bar --n "${n:-100}")
          ;;
        *) reply_tool "$id_json" true "hsc_jump mode must be ir|crt|hex|steel-bar"; return ;;
      esac
      if [[ -n "$outp" ]]; then
        is_safe_path "$outp" || { reply_tool "$id_json" true "invalid out path"; return; }
        cmd+=(-o "$outp")
      fi
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_spirv)
      local mode w h m p1 p2 c0 cr cn bias delta kind outp
      mode="$(jq -r '.mode // "1d"' <<< "$args_json")"
      w="$(jq -r '.w // empty' <<< "$args_json")"
      h="$(jq -r '.h // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      p1="$(jq -r '.p1 // empty' <<< "$args_json")"
      p2="$(jq -r '.p2 // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      cr="$(jq -r '.cr // empty' <<< "$args_json")"
      cn="$(jq -r '.cn // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      delta="$(jq -r '.delta // empty' <<< "$args_json")"
      kind="$(jq -r '.kind // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      is_safe_path "$outp" || { reply_tool "$id_json" true "hsc_spirv requires valid out path"; return; }
      local cmd=()
      case "$mode" in
        1d)
          cmd=("$HSC_CLI" spirv -o "$outp")
          [[ -n "$w" ]]    && cmd+=(--w "$w")
          [[ -n "$m" ]]    && cmd+=(--m "$m")
          [[ -n "$c0" ]]   && cmd+=(--c0 "$c0")
          [[ -n "$cr" ]]   && cmd+=(--cr "$cr")
          [[ -n "$bias" ]] && cmd+=(--bias "$bias")
          [[ -n "$kind" ]] && cmd+=(--kind "$kind")
          ;;
        crt)
          cmd=("$HSC_CLI" crt --target spv -o "$outp")
          [[ -n "$p1" ]]   && cmd+=(--p1 "$p1")
          [[ -n "$p2" ]]   && cmd+=(--p2 "$p2")
          [[ -n "$w" ]]    && cmd+=(--w "$w")
          [[ -n "$c0" ]]   && cmd+=(--c0 "$c0")
          [[ -n "$cr" ]]   && cmd+=(--cr "$cr")
          [[ -n "$bias" ]] && cmd+=(--bias "$bias")
          ;;
        hex)
          cmd=("$HSC_CLI" hex --target spv -o "$outp")
          [[ -n "$w" ]]  && cmd+=(--w "$w")
          [[ -n "$h" ]]  && cmd+=(--h "$h")
          [[ -n "$m" ]]  && cmd+=(--m "$m")
          [[ -n "$c0" ]] && cmd+=(--c0 "$c0")
          [[ -n "$cn" ]] && cmd+=(--cn "$cn")
          ;;
        cpe)
          cmd=("$HSC_CLI" model-physics --target cpe-spv -o "$outp")
          [[ -n "$w" ]]     && cmd+=(--w "$w")
          [[ -n "$delta" ]] && cmd+=(--delta "$delta")
          ;;
        scout)
          local sbase
          sbase="$(jq -r '.base // empty' <<< "$args_json")"
          cmd=("$HSC_CLI" scout-silicon --target scout-spv -o "$outp")
          [[ -n "$w" ]]     && cmd+=(--w "$w")
          [[ -n "$sbase" ]] && cmd+=(--base "$sbase")
          ;;
        ico)
          local rsq
          rsq="$(jq -r '.r_sq // empty' <<< "$args_json")"
          cmd=("$HSC_CLI" scout-silicon --target ico-spv -o "$outp")
          [[ -n "$rsq" ]] && cmd+=(--r-sq "$rsq")
          ;;
        *) reply_tool "$id_json" true "hsc_spirv mode must be 1d|crt|hex|cpe|scout|ico"; return ;;
      esac
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      if (( rc == 0 )) && [[ -f "$outp" ]]; then
        local sz sha finfo
        sz="$(stat -c '%s' "$outp" 2>/dev/null || echo 0)"
        sha="$(sha256sum "$outp" | awk '{print $1}')"
        finfo="$(file -b "$outp" 2>/dev/null || echo 'binary')"
        out="${out}${out:+$'\n'}SPIRV_EMITTED: mode=$mode path=$outp bytes=$sz sha256=$sha file=$finfo"
      fi
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_silicon)
      local tgt w m ticks c0 bias seed lanes p1 p2 p3 sq hex ten k m1 r1 m2 r2 q outp
      tgt="$(jq -r '.target // empty' <<< "$args_json")"
      w="$(jq -r '.w // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      ticks="$(jq -r '.ticks // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      seed="$(jq -r '.seed // empty' <<< "$args_json")"
      lanes="$(jq -r '.lanes // empty' <<< "$args_json")"
      p1="$(jq -r '.p1 // empty' <<< "$args_json")"
      p2="$(jq -r '.p2 // empty' <<< "$args_json")"
      p3="$(jq -r '.p3 // empty' <<< "$args_json")"
      sq="$(jq -r '.sq // empty' <<< "$args_json")"
      hex="$(jq -r '.hex // empty' <<< "$args_json")"
      ten="$(jq -r '.ten // empty' <<< "$args_json")"
      k="$(jq -r '.k // empty' <<< "$args_json")"
      m1="$(jq -r '.m1 // empty' <<< "$args_json")"
      r1="$(jq -r '.r1 // empty' <<< "$args_json")"
      m2="$(jq -r '.m2 // empty' <<< "$args_json")"
      r2="$(jq -r '.r2 // empty' <<< "$args_json")"
      q="$(jq -r '.q // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      is_safe_path "$outp" || { reply_tool "$id_json" true "hsc_silicon requires valid out path"; return; }
      local cmd=()
      case "$tgt" in
        x86)
          cmd=("$HSC_CLI" elf-x86 -o "$outp")
          [[ -n "$m" ]]     && cmd+=(--m "$m")
          [[ -n "$ticks" ]] && cmd+=(--ticks "$ticks")
          [[ -n "$c0" ]]    && cmd+=(--c0 "$c0")
          [[ -n "$bias" ]]  && cmd+=(--bias "$bias")
          [[ -n "$seed" ]]  && cmd+=(--seed "$seed")
          ;;
        avx2)
          cmd=("$HSC_CLI" elf-avx2 -o "$outp")
          [[ -n "$c0" ]]    && cmd+=(--c0 "$c0")
          [[ -n "$bias" ]]  && cmd+=(--bias "$bias")
          [[ -n "$lanes" ]] && cmd+=(--lanes "$lanes")
          ;;
        riscv)
          cmd=("$HSC_CLI" elf-riscv -o "$outp")
          [[ -n "$w" ]]    && cmd+=(--w "$w")
          [[ -n "$m" ]]    && cmd+=(--m "$m")
          [[ -n "$c0" ]]   && cmd+=(--c0 "$c0")
          [[ -n "$bias" ]] && cmd+=(--bias "$bias")
          [[ -n "$seed" ]] && cmd+=(--seed "$seed")
          ;;
        crt-x86)
          cmd=("$HSC_CLI" crt --target x86 -o "$outp")
          [[ -n "$p1" ]]    && cmd+=(--p1 "$p1")
          [[ -n "$p2" ]]    && cmd+=(--p2 "$p2")
          [[ -n "$p3" ]]    && cmd+=(--p3 "$p3")
          [[ -n "$c0" ]]    && cmd+=(--a "$c0")
          [[ -n "$seed" ]]  && cmd+=(--seed "$seed")
          [[ -n "$ticks" ]] && cmd+=(--ticks "$ticks")
          ;;
        pca31)
          cmd=("$HSC_CLI" pca31 -o "$outp")
          [[ -n "$sq" ]]  && cmd+=(--sq "$sq")
          [[ -n "$hex" ]] && cmd+=(--hex "$hex")
          [[ -n "$ten" ]] && cmd+=(--ten "$ten")
          ;;
        wheel)
          cmd=("$HSC_CLI" wheel -o "$outp" --k "${k:-7}")
          ;;
        judge)
          cmd=("$HSC_CLI" judge-elf -o "$outp")
          [[ -n "$m1" ]] && cmd+=(--m1 "$m1")
          [[ -n "$r1" ]] && cmd+=(--r1 "$r1")
          [[ -n "$m2" ]] && cmd+=(--m2 "$m2")
          [[ -n "$r2" ]] && cmd+=(--r2 "$r2")
          [[ -n "$q" ]]  && cmd+=(--q "$q")
          ;;
        cpe-avx2)
          cmd=("$HSC_CLI" model-physics --target cpe-avx2 -o "$outp")
          [[ -n "$p1" ]] && cmd+=(--p1 "$p1")
          [[ -n "$p2" ]] && cmd+=(--p2 "$p2")
          ;;
        ew-x86)
          local nd
          nd="$(jq -r '.n // empty' <<< "$args_json")"
          cmd=("$HSC_CLI" model-physics --target ew-x86 -o "$outp")
          [[ -n "$nd" ]] && cmd+=(--n "$nd")
          ;;
        fermat-x86)
          local sbase scnt
          sbase="$(jq -r '.base // empty' <<< "$args_json")"
          scnt="$(jq -r '.count // empty' <<< "$args_json")"
          cmd=("$HSC_CLI" scout-silicon --target fermat-x86 -o "$outp")
          [[ -n "$sbase" ]] && cmd+=(--base "$sbase")
          [[ -n "$scnt" ]]  && cmd+=(--count "$scnt")
          ;;
        wheel-avx2)
          local sbase
          sbase="$(jq -r '.base // empty' <<< "$args_json")"
          cmd=("$HSC_CLI" scout-silicon --target wheel-avx2 -o "$outp")
          [[ -n "$sbase" ]] && cmd+=(--base "$sbase")
          ;;
        holo-x86|snf-x86)
          local sbase scnt
          sbase="$(jq -r '.base // empty' <<< "$args_json")"
          scnt="$(jq -r '.count // empty' <<< "$args_json")"
          cmd=("$HSC_CLI" scout-silicon --target "$tgt" -o "$outp")
          [[ -n "$sbase" ]] && cmd+=(--base "$sbase")
          [[ -n "$scnt" ]]  && cmd+=(--count "$scnt")
          ;;
        ico-x86)
          local sbase scnt rsq
          sbase="$(jq -r '.base // empty' <<< "$args_json")"
          scnt="$(jq -r '.count // empty' <<< "$args_json")"
          rsq="$(jq -r '.r_sq // empty' <<< "$args_json")"
          cmd=("$HSC_CLI" scout-silicon --target ico-x86 -o "$outp")
          [[ -n "$sbase" ]] && cmd+=(--base "$sbase")
          [[ -n "$scnt" ]]  && cmd+=(--count "$scnt")
          [[ -n "$rsq" ]]   && cmd+=(--r-sq "$rsq")
          ;;
        *) reply_tool "$id_json" true "hsc_silicon target must be x86|avx2|riscv|crt-x86|pca31|wheel|judge|cpe-avx2|ew-x86|fermat-x86|wheel-avx2|holo-x86|snf-x86|ico-x86"; return ;;
      esac
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      if (( rc == 0 )) && [[ -f "$outp" ]]; then
        local sz sha
        sz="$(stat -c '%s' "$outp" 2>/dev/null || echo 0)"
        sha="$(sha256sum "$outp" | awk '{print $1}')"
        out="${out}${out:+$'\n'}SILICON_ELF_EMITTED: target=$tgt path=$outp bytes=$sz sha256=$sha"
      fi
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_netlist)
      local mode w h m c0 cr cl cn bias seed outp summ
      mode="$(jq -r '.mode // "1d"' <<< "$args_json")"
      w="$(jq -r '.w // empty' <<< "$args_json")"
      h="$(jq -r '.h // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      cr="$(jq -r '.cr // empty' <<< "$args_json")"
      cl="$(jq -r '.cl // empty' <<< "$args_json")"
      cn="$(jq -r '.cn // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      seed="$(jq -r '.seed // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      summ="$(jq -r '.summary // false' <<< "$args_json")"
      local cmd=()
      case "$mode" in
        1d)
          cmd=("$HSC_CLI" netlist)
          [[ -n "$w" ]]    && cmd+=(--w "$w")
          [[ -n "$m" ]]    && cmd+=(--m "$m")
          [[ -n "$c0" ]]   && cmd+=(--c0 "$c0")
          [[ -n "$cr" ]]   && cmd+=(--cr "$cr")
          [[ -n "$cl" ]]   && cmd+=(--cl "$cl")
          [[ -n "$bias" ]] && cmd+=(--bias "$bias")
          [[ -n "$seed" ]] && cmd+=(--seed "$seed")
          [[ "$summ" == "true" ]] && cmd+=(--summary)
          if [[ -n "$outp" ]]; then
            is_safe_path "$outp" || { reply_tool "$id_json" true "invalid out path"; return; }
            cmd+=(-o "$outp")
          fi
          ;;
        hex)
          cmd=("$HSC_CLI" hex --target verilog)
          [[ -n "$w" ]]  && cmd+=(--w "$w")
          [[ -n "$h" ]]  && cmd+=(--h "$h")
          [[ -n "$m" ]]  && cmd+=(--m "$m")
          [[ -n "$c0" ]] && cmd+=(--c0 "$c0")
          [[ -n "$cn" ]] && cmd+=(--cn "$cn")
          if [[ -n "$outp" ]]; then
            is_safe_path "$outp" || { reply_tool "$id_json" true "invalid out path"; return; }
            cmd+=(-o "$outp")
          fi
          ;;
        rtl-equiv)
          cmd=("$HSC_CLI" rtl-equiv)
          [[ -n "$m" ]]    && cmd+=(--m "$m")
          [[ -n "$c0" ]]   && cmd+=(--c0 "$c0")
          [[ -n "$cr" ]]   && cmd+=(--cr "$cr")
          [[ -n "$cl" ]]   && cmd+=(--cl "$cl")
          [[ -n "$seed" ]] && cmd+=(--seed "$seed")
          ;;
        *) reply_tool "$id_json" true "hsc_netlist mode must be 1d|hex|rtl-equiv"; return ;;
      esac
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_gate)
      local fpath libs stand pure ord ap
      fpath="$(jq -r '.file // empty' <<< "$args_json")"
      libs="$(jq -r '.libs // empty' <<< "$args_json")"
      stand="$(jq -r '.standalone // false' <<< "$args_json")"
      pure="$(jq -r '.pure_lib // false' <<< "$args_json")"
      ord="$(jq -r '.orders // 12' <<< "$args_json")"
      ap="$(jq -r '.assert_pass // false' <<< "$args_json")"
      is_safe_path "$fpath" || { reply_tool "$id_json" true "hsc_gate requires valid file path"; return; }
      local cmd=("$HSC_GATE" "$fpath" --orders "$ord")
      if [[ "$stand" == "true" ]]; then
        cmd+=(--standalone)
      elif [[ -n "$libs" ]]; then
        cmd+=(--libs "$libs")
      fi
      [[ "$pure" == "true" ]] && cmd+=(--pure-lib)
      [[ "$ap" == "true" ]]   && cmd+=(--assert-pass)
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_self_host)
      out="$("$HSC_CLI" self-host 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_audit_stepping)
      local target eco strict jout
      target="$(jq -r '.target // empty' <<< "$args_json")"
      eco="$(jq -r '.ecosystem // false' <<< "$args_json")"
      strict="$(jq -r '.strict // false' <<< "$args_json")"
      jout="$(jq -r '.json // false' <<< "$args_json")"
      local cmd=("$HSC_CLI" audit-stepping --c7-check)
      [[ "$strict" == "true" ]] && cmd+=(--strict)
      [[ "$jout" == "true" ]]   && cmd+=(--json)
      if [[ "$eco" == "true" ]]; then
        cmd+=(--ecosystem)
      elif [[ -n "$target" ]]; then
        is_safe_path "$target" || { reply_tool "$id_json" true "invalid target path"; return; }
        cmd+=("$target")
      fi
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_graphify)
      local outp
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      local cmd=("$HSC_CLI" graphify)
      if [[ -n "$outp" ]]; then
        is_safe_path "$outp" || { reply_tool "$id_json" true "invalid out path"; return; }
        cmd+=("$outp")
      fi
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_desugar)
      local src mode outp tmpf="" in_path=""
      src="$(jq -r '.src // empty' <<< "$args_json")"
      mode="$(jq -r '.mode // "desugar"' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      [[ -n "$src" ]] || { reply_tool "$id_json" true "hsc_desugar requires non-empty src"; return; }
      if [[ -f "$src" ]]; then
        in_path="$src"
      else
        tmpf="$(mktemp /tmp/hsc_mcp_desug_XXXXXX.hny)"
        printf '%s\n' "$src" > "$tmpf"
        in_path="$tmpf"
      fi
      local -a ldirs=()
      mapfile -t ldirs < <(jq -r '(.lib_dirs // [])[]' <<< "$args_json")
      local cmd=()
      case "$mode" in
        desugar|resolve)
          cmd=("$HSC_CLI" desugar "$in_path")
          [[ "$mode" == "resolve" ]] && cmd+=(--resolve)
          local ld
          for ld in "${ldirs[@]}"; do
            is_safe_path "$ld" || { [[ -n "$tmpf" ]] && rm -f "$tmpf"; reply_tool "$id_json" true "invalid lib_dir: $ld"; return; }
            cmd+=(--lib-dir "$ld")
          done
          if [[ -n "$outp" ]]; then
            is_safe_path "$outp" || { [[ -n "$tmpf" ]] && rm -f "$tmpf"; reply_tool "$id_json" true "invalid out path"; return; }
            cmd+=(-o "$outp")
          fi
          ;;
        diag)         cmd=("$HSC_CLI" diag "$in_path") ;;
        check-syntax) cmd=("$HSC_CLI" check-syntax "$in_path") ;;
        imports)      cmd=("$HSC_CLI" imports "$in_path") ;;
        *) [[ -n "$tmpf" ]] && rm -f "$tmpf"; reply_tool "$id_json" true "hsc_desugar mode must be desugar|resolve|diag|check-syntax|imports"; return ;;
      esac
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      [[ -n "$tmpf" ]] && rm -f "$tmpf"
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_silicon_ast)
      local src tgt outp dorun tmpf="" in_path=""
      src="$(jq -r '.src // empty' <<< "$args_json")"
      tgt="$(jq -r '.target // "avx2"' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      dorun="$(jq -r '.run // false' <<< "$args_json")"
      [[ -n "$src" ]] || { reply_tool "$id_json" true "hsc_silicon_ast requires non-empty src"; return; }
      is_safe_path "$outp" || { reply_tool "$id_json" true "hsc_silicon_ast requires valid out path"; return; }
      if [[ -f "$src" ]]; then
        in_path="$src"
      else
        tmpf="$(mktemp /tmp/hsc_mcp_silast_XXXXXX.hny)"
        printf '%s\n' "$src" > "$tmpf"
        in_path="$tmpf"
      fi
      local cmd=("$HSC_CLI" silicon-ast "$in_path" --target "$tgt" -o "$outp")
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      [[ -n "$tmpf" ]] && rm -f "$tmpf"
      if (( rc == 0 )) && [[ -f "$outp" ]]; then
        local sz sha
        sz="$(stat -c '%s' "$outp" 2>/dev/null || echo 0)"
        sha="$(sha256sum "$outp" | awk '{print $1}')"
        out="${out}${out:+$'\n'}SILICON_AST_EMITTED: target=$tgt path=$outp bytes=$sz sha256=$sha"
        if [[ "$dorun" == "true" && "$tgt" == "avx2" && -f "$outp" ]]; then
          chmod +x "$outp" 2>/dev/null || true
          local run_out="" run_rc=0
          run_out="$("$outp" 2>&1)" || run_rc=$?
          out="${out}"$'\n'"SILICON_AST_RUN: exit=$run_rc"$'\n'"${run_out}"
        fi
      fi
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_talk_build)
      local outp leak src dores allowu primkb
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      leak="$(jq -r '.leak // false' <<< "$args_json")"
      src="$(jq -r '.src // empty' <<< "$args_json")"
      dores="$(jq -r '.resolve // false' <<< "$args_json")"
      allowu="$(jq -r '.allow_until // false' <<< "$args_json")"
      primkb="$(jq -r '.prim_kb // empty' <<< "$args_json")"
      is_safe_path "$outp" || { reply_tool "$id_json" true "hsc_talk_build requires valid out path"; return; }
      local cmd=()
      if [[ -n "$src" ]]; then
        cmd=("$HSC_CLI" compile "$src" --talk -o "$outp")
        [[ "$dores" == "true" ]] && cmd+=(--resolve)
        local -a ldirs=()
        mapfile -t ldirs < <(jq -r '(.lib_dirs // [])[]' <<< "$args_json")
        local ld
        for ld in "${ldirs[@]}"; do
          is_safe_path "$ld" || { reply_tool "$id_json" true "invalid lib_dir: $ld"; return; }
          cmd+=(--lib-dir "$ld")
        done
        [[ "$allowu" == "true" ]] && cmd+=(--allow-until)
        [[ -n "$primkb" ]] && cmd+=(--prim-kb "$primkb")
      else
        cmd=("$HSC_CLI" talk-build "$outp")
        [[ "$leak" == "true" ]] && cmd+=(--leak)
      fi
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      if (( rc == 0 )) && [[ -f "$outp" ]]; then
        local sz sha
        sz="$(stat -c '%s' "$outp" 2>/dev/null || echo 0)"
        sha="$(sha256sum "$outp" | awk '{print $1}')"
        out="${out}${out:+$'\n'}TALK_SERVER_EMITTED: path=$outp bytes=$sz sha256=$sha"
      fi
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_check)
      local mode src ord ap allowu tmpf="" in_path=""
      mode="$(jq -r '.mode // "orders"' <<< "$args_json")"
      src="$(jq -r '.src // empty' <<< "$args_json")"
      ord="$(jq -r '.orders // 12' <<< "$args_json")"
      ap="$(jq -r '.assert_pass // false' <<< "$args_json")"
      allowu="$(jq -r '.allow_until // false' <<< "$args_json")"
      local -a extra_args=()
      mapfile -t extra_args < <(jq -r '(.args // [])[]' <<< "$args_json")
      if [[ -n "$src" ]]; then
        if [[ -f "$src" ]]; then
          in_path="$src"
        else
          tmpf="$(mktemp /tmp/hsc_mcp_chk_XXXXXX.hny)"
          printf '%s\n' "$src" > "$tmpf"
          in_path="$tmpf"
        fi
      fi
      local cmd=("$HSC_CLI" check)
      case "$mode" in
        orders)
          [[ -n "$in_path" ]] || { reply_tool "$id_json" true "hsc_check mode=orders requires src"; return; }
          cmd+=(--orders "$ord")
          [[ "$ap" == "true" ]] && cmd+=(--assert-pass)
          [[ "$allowu" == "true" ]] && cmd+=(--allow-until)
          cmd+=("$in_path")
          ;;
        know)
          cmd+=(--check-know)
          if [[ -n "$in_path" ]]; then cmd+=("$in_path"); else cmd+=("${extra_args[@]}"); fi
          ;;
        crystal)
          cmd+=(--check-crystal)
          if [[ -n "$in_path" ]]; then cmd+=("$in_path"); else cmd+=("${extra_args[@]}"); fi
          ;;
        quasicrystal) cmd+=(--quasicrystal "${extra_args[@]}") ;;
        primes)       cmd+=(--primes "${extra_args[@]}") ;;
        standing)     cmd+=(--standing "${extra_args[@]}") ;;
        *) [[ -n "$tmpf" ]] && rm -f "$tmpf"; reply_tool "$id_json" true "hsc_check mode must be orders|know|crystal|quasicrystal|primes|standing"; return ;;
      esac
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      [[ -n "$tmpf" ]] && rm -f "$tmpf"
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    *)
      reply_tool "$id_json" true "no such tool: $name"
      ;;
  esac
}

while IFS= read -r line; do
  line="${line%$'\r'}"
  [[ -n "${line// /}" ]] || continue
  jq -e . >/dev/null 2>&1 <<< "$line" || continue

  has_id="$(jq -r 'has("id")' <<< "$line")"
  id_json="$(jq -c '.id // null' <<< "$line")"
  method="$(jq -r '.method // empty' <<< "$line")"

  case "$method" in
    initialize)
      proto="$(jq -r '.params.protocolVersion // "2024-11-05"' <<< "$line")"
      res="$(jq -cn --arg pv "$proto" --arg ver "$HSC_VER" --arg ins "$INSTRUCTIONS" \
        '{protocolVersion:$pv, capabilities:{tools:{}}, serverInfo:{name:"honeyspeakc", version:$ver}, instructions:$ins}')"
      reply_ok "$id_json" "$res"
      ;;
    ping)
      [[ "$has_id" == "true" ]] && reply_ok "$id_json" '{}'
      ;;
    tools/list)
      res="$(jq -cn --argjson tools "$TOOLS_JSON" '{tools:$tools}')"
      reply_ok "$id_json" "$res"
      ;;
    tools/call)
      tname="$(jq -r '.params.name // empty' <<< "$line")"
      targs="$(jq -c '.params.arguments // {}' <<< "$line")"
      run_tool "$id_json" "$tname" "$targs"
      ;;
    notifications/*)
      ;;
    *)
      [[ "$has_id" == "true" ]] && reply_err "$id_json" -32601 "method not found: $method"
      ;;
  esac
done
