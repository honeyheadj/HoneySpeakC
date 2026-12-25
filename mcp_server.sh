#!/usr/bin/env bash
# HoneySpeakC (`मधुवाक्संकलकः`) — Native Stdio MCP Server (JSON-RPC 2.0 NDJSON)
# 100% Pure HoneySpeak (`~/bin/hny`) + POSIX Bash + jq — ZERO Rust, ZERO C, ZERO Python, ZERO Node.js.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HSC_CLI="$ROOT/honeyspeakc.sh"
HSC_GATE="$ROOT/hsc_gate.sh"

INSTRUCTIONS="HoneySpeakC (मधुवाक्संकलकः, /home/kingchipo/AGDEV/honeyspeakc) is the self-hosted 100% pure-HoneySpeak compiler (zero Rust/C/Python/JS, JUMPS & HOLDINGS ONLY, Nothing stepped.). Use hsc_treeshake to eliminate multi-MiB source concatenation (>99% reduction, bit-exact), hsc_jump to lower IR to O(log T) after-T jump-only .hny, hsc_spirv for direct SPIR-V 1.3 GPU binaries, hsc_silicon for native Linux x86-64/AVX2 SIMD & RISC-V RVV ELF-64 binaries, hsc_netlist for 1-cycle Verilog-2001 systolic RTL, hsc_gate for Law L1 --orders 12 gating, hsc_dispatch for 7/7 Deva==IAST Sanskrit commands, and hsc_self_host for Stage 1 == Stage 2 SHA-256 verification."

TOOLS_JSON='[
  {
    "name": "hsc_dispatch",
    "description": "Bilingual Sanskrit compiler dispatch (Deva == IAST: मधुवाक्संकलकः/madhuvāksaṃkalakaḥ, संकलकः/saṃkalakaḥ, वृक्षशोधनम्/vṛkṣaśodhanam, लङ्घनम्/laṅghanam, कणकूटः/kaṇakūṭaḥ, शिलायन्त्रम्/śilāyantram, परिपथजालम्/paripathajālam).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "term": { "type": "string", "description": "Devanagari or IAST compiler command term." }
      },
      "required": ["term"]
    }
  },
  {
    "name": "hsc_treeshake",
    "description": "Tree-shake any multi-MiB .hny bundle down to the exact minimal reachable dependency closure (>99% stripped) with optional bit-exact hny verification.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "bundle": { "type": "string", "description": "Absolute path to input .hny bundle." },
        "expr":   { "type": "string", "description": "Entry HoneySpeak ask expression." },
        "out":    { "type": "string", "description": "Output .hny file path." },
        "verify": { "type": "boolean", "description": "Verify bit-exact output and timing vs full bundle." }
      },
      "required": ["bundle", "expr", "out"]
    }
  },
  {
    "name": "hsc_jump",
    "description": "Lower canonical IR (kind 1=stencil, 2=affine, 3=gate, 4=choice-between-jumps) into standalone jump-only O(log T) Honey V1 .hny (Nothing stepped.).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "kind":  { "type": "integer", "description": "1=stencil, 2=affine, 3=gate, 4=cbj" },
        "w":     { "type": "integer" },
        "h":     { "type": "integer" },
        "m":     { "type": "integer" },
        "ticks": { "type": "integer" },
        "c0":    { "type": "integer" },
        "cr":    { "type": "integer" },
        "cl":    { "type": "integer" },
        "bias":  { "type": "integer" },
        "seed":  { "type": "integer" },
        "out":   { "type": "string", "description": "Optional output .hny file path." }
      },
      "required": ["kind"]
    }
  },
  {
    "name": "hsc_spirv",
    "description": "Emit a raw SPIR-V 1.3 GPU compute shader binary (.spv) directly from pure HoneySpeak bytes(n, k) with zero C/Rust/GLSL compilers.",
    "inputSchema": {
      "type": "object",
      "properties": {
        "w":    { "type": "integer" },
        "m":    { "type": "integer" },
        "c0":   { "type": "integer" },
        "cr":   { "type": "integer" },
        "bias": { "type": "integer" },
        "kind": { "type": "integer", "description": "1=stencil (default) or 3=zero choice gate" },
        "out":  { "type": "string", "description": "Output .spv path." }
      },
      "required": ["out"]
    }
  },
  {
    "name": "hsc_silicon",
    "description": "Emit a native silicon ELF-64 binary directly from pure HoneySpeak bytes(n, k): x86 (10^12-tick jump), avx2 (256-bit 8-lane SIMD), or riscv (RV64GC+RVV 1.0).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "target": { "type": "string", "enum": ["x86", "avx2", "riscv"] },
        "w":      { "type": "integer" },
        "m":      { "type": "integer" },
        "ticks":  { "type": "integer" },
        "c0":     { "type": "integer" },
        "bias":   { "type": "integer" },
        "seed":   { "type": "integer" },
        "lanes":  { "type": "string", "description": "Comma-separated 8 u32 lanes for avx2 (e.g. 1,2,3,4,5,6,7,8)." },
        "out":    { "type": "string", "description": "Output .elf path." }
      },
      "required": ["target", "out"]
    }
  },
  {
    "name": "hsc_netlist",
    "description": "Emit synthesizable Verilog-2001 1-cycle systolic hardware RTL (.v) directly from HoneySpeak holding+along IR (HE-MOV-06 local wires).",
    "inputSchema": {
      "type": "object",
      "properties": {
        "w":       { "type": "integer" },
        "m":       { "type": "integer" },
        "c0":      { "type": "integer" },
        "cr":      { "type": "integer" },
        "cl":      { "type": "integer" },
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
        "libs":        { "type": "integer", "description": "Number of HoneySpeakC layers (0..6, default 6)." },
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
    "description": "Run Stage 0 -> Stage 1 == Stage 2 SHA-256 self-hosting fixed-point verification on HoneySpeakC itself.",
    "inputSchema": {
      "type": "object",
      "properties": {}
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
    hsc_dispatch)
      local term
      term="$(jq -r '.term // empty' <<< "$args_json")"
      [[ -n "$term" ]] || { reply_tool "$id_json" true "hsc_dispatch requires non-empty term"; return; }
      out="$("$HSC_CLI" dispatch "$term" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_treeshake)
      local bundle expr outp ver
      bundle="$(jq -r '.bundle // empty' <<< "$args_json")"
      expr="$(jq -r '.expr // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      ver="$(jq -r '.verify // false' <<< "$args_json")"
      if ! is_safe_path "$bundle" || ! is_safe_path "$outp" || [[ -z "$expr" ]]; then
        reply_tool "$id_json" true "hsc_treeshake requires valid bundle, expr, and out"
        return
      fi
      local cmd=("$HSC_CLI" treeshake "$bundle" "$expr" -o "$outp")
      [[ "$ver" == "true" ]] && cmd+=(--verify)
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_jump)
      local kind w h m ticks c0 cr cl bias seed outp
      kind="$(jq -r '.kind // 1' <<< "$args_json")"
      w="$(jq -r '.w // empty' <<< "$args_json")"
      h="$(jq -r '.h // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      ticks="$(jq -r '.ticks // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      cr="$(jq -r '.cr // empty' <<< "$args_json")"
      cl="$(jq -r '.cl // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      seed="$(jq -r '.seed // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      local cmd=("$HSC_CLI" jump --kind "$kind")
      [[ -n "$w" ]]     && cmd+=(--w "$w")
      [[ -n "$h" ]]     && cmd+=(--h "$h")
      [[ -n "$m" ]]     && cmd+=(--m "$m")
      [[ -n "$ticks" ]] && cmd+=(--ticks "$ticks")
      [[ -n "$c0" ]]    && cmd+=(--c0 "$c0")
      [[ -n "$cr" ]]    && cmd+=(--cr "$cr")
      [[ -n "$cl" ]]    && cmd+=(--cl "$cl")
      [[ -n "$bias" ]]  && cmd+=(--bias "$bias")
      [[ -n "$seed" ]]  && cmd+=(--seed "$seed")
      if [[ -n "$outp" ]]; then
        is_safe_path "$outp" || { reply_tool "$id_json" true "invalid out path"; return; }
        cmd+=(-o "$outp")
      fi
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_spirv)
      local w m c0 cr bias kind outp
      w="$(jq -r '.w // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      cr="$(jq -r '.cr // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      kind="$(jq -r '.kind // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      is_safe_path "$outp" || { reply_tool "$id_json" true "hsc_spirv requires valid out path"; return; }
      local cmd=("$HSC_CLI" spirv -o "$outp")
      [[ -n "$w" ]]    && cmd+=(--w "$w")
      [[ -n "$m" ]]    && cmd+=(--m "$m")
      [[ -n "$c0" ]]   && cmd+=(--c0 "$c0")
      [[ -n "$cr" ]]   && cmd+=(--cr "$cr")
      [[ -n "$bias" ]] && cmd+=(--bias "$bias")
      [[ -n "$kind" ]] && cmd+=(--kind "$kind")
      out="$("${cmd[@]}" 2>&1)" || rc=$?
      if (( rc == 0 )) && [[ -f "$outp" ]]; then
        local sz sha finfo
        sz="$(stat -c '%s' "$outp" 2>/dev/null || echo 0)"
        sha="$(sha256sum "$outp" | awk '{print $1}')"
        finfo="$(file -b "$outp" 2>/dev/null || echo 'binary')"
        out="${out}${out:+$'\n'}SPIRV_EMITTED: path=$outp bytes=$sz sha256=$sha file=$finfo"
      fi
      reply_tool "$id_json" "$([[ $rc -eq 0 ]] && echo false || echo true)" "$out"
      ;;
    hsc_silicon)
      local tgt w m ticks c0 bias seed lanes outp
      tgt="$(jq -r '.target // empty' <<< "$args_json")"
      w="$(jq -r '.w // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      ticks="$(jq -r '.ticks // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      seed="$(jq -r '.seed // empty' <<< "$args_json")"
      lanes="$(jq -r '.lanes // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      is_safe_path "$outp" || { reply_tool "$id_json" true "hsc_silicon requires valid out path"; return; }
      local sub=""
      case "$tgt" in
        x86)   sub="elf-x86" ;;
        avx2)  sub="elf-avx2" ;;
        riscv) sub="elf-riscv" ;;
        *) reply_tool "$id_json" true "hsc_silicon target must be x86|avx2|riscv"; return ;;
      esac
      local cmd=("$HSC_CLI" "$sub" -o "$outp")
      [[ -n "$w" ]]     && cmd+=(--w "$w")
      [[ -n "$m" ]]     && cmd+=(--m "$m")
      [[ -n "$ticks" ]] && cmd+=(--ticks "$ticks")
      [[ -n "$c0" ]]    && cmd+=(--c0 "$c0")
      [[ -n "$bias" ]]  && cmd+=(--bias "$bias")
      [[ -n "$seed" ]]  && cmd+=(--seed "$seed")
      [[ -n "$lanes" ]] && cmd+=(--lanes "$lanes")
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
      local w m c0 cr cl bias seed outp summ
      w="$(jq -r '.w // empty' <<< "$args_json")"
      m="$(jq -r '.m // empty' <<< "$args_json")"
      c0="$(jq -r '.c0 // empty' <<< "$args_json")"
      cr="$(jq -r '.cr // empty' <<< "$args_json")"
      cl="$(jq -r '.cl // empty' <<< "$args_json")"
      bias="$(jq -r '.bias // empty' <<< "$args_json")"
      seed="$(jq -r '.seed // empty' <<< "$args_json")"
      outp="$(jq -r '.out // empty' <<< "$args_json")"
      summ="$(jq -r '.summary // false' <<< "$args_json")"
      local cmd=("$HSC_CLI" netlist)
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
      res="$(jq -cn --arg pv "$proto" --arg ins "$INSTRUCTIONS" \
        '{protocolVersion:$pv, capabilities:{tools:{}}, serverInfo:{name:"honeyspeakc", version:"0.1.0"}, instructions:$ins}')"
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
