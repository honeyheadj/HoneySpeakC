# Test 18 Pre-Run Prediction Sheet — HoneySpeakC Layer C14 General HoneySpeak AST Parser (`src/hsc_ast_parser.hny`, `वाक्यविन्यासः` / `vākyavinyāsaḥ`)

**Sealed BEFORE creating or running `src/hsc_ast_parser.hny` and `tests/t18_ast_parser_c14.hny`.**

---

## 1. Architectural Contract (`C14`, prefix `hsa_` / `HSA_`)
- 100% Pure HoneySpeak / Honey V1 (ZERO Rust, ZERO C, ZERO Python, ZERO JS).
- Depends ONLY on Layer `C1` (`src/hsc_ir.hny`), merges cleanly at position `#14` in `libs.list` with `0` collisions across all `89+` native / `147+` ecosystem libraries.
- Uses `O(1)` cons-cell stacks (`[len, [head, tail]]`) and explicit-stack Shunting-Yard parsing (zero recursion in Honey V1 definitions; every unavoidable variable-length scan/parse `until()` carries `-- choice <sym>: <why>` passing `audit_stepping.sh --strict --c7-check`).
- Parses multi-line HoneySpeak programs (constants, multi-param functions `f(x, y) = ...`, comments `-- ...`, `;` or newline separators, UTF-8 Devanagari/IAST string literals and identifiers, bilingual `कार्यम्`/`kāryam`, `पृच्छ`/`pṛccha`, `ask`, full operator precedence `+ - * div mod ^ == != < <= > >=`, unary `-`, parenthesized sub-expressions, `[false_e, true_e] at [cond]` and `[a, b] at (cond)` conditional selection, `if(c, t, f)`, and nested function calls).

## 2. Falsifiable Pre-Run Predictions (`tests/t18_ast_parser_c14.hny`)
1. **`T18_STACK_TOK_PASS`:** `O(1)` cons-cell stack (`hsa_push`/`hsa_top`/`hsa_pop`/`hsa_rev`) + tokenizer handle integers, negative unary `-`, UTF-8 Devanagari/IAST strings (`"इत्यपि"`), `--` comments, all 6 relational ops (`== != < <= > >=`), keywords (`ask`, `पृच्छ`, `pṛccha`, `div`, `mod`, `at`, `कार्यम्`, `kāryam`), and reject illegal characters (`@`) with `HSA_TK_ERR`.
2. **`T18_PREC_EXPR_PASS`:** Operator precedence produces exact ASTs: `2 + 3 * 4` parses as `+(2, *(3, 4))`; `(2 + 3) * 4` parses as `*(+(2, 3), 4)`; `2 ^ 3 ^ 2` parses right-associatively as `^(2, ^(3, 2))`; `-3 + 5` parses as `+(-(3), 5)`; `10 - 3 - 2` parses left-associatively as `-(-(10, 3), 2)`; `a + b == c * d` parses comparison below `+` and `*`.
3. **`T18_CALL_SEL_PASS`:** Function calls `f(1, g(2, 3))` parse into `[HSA_ND_CALL, "f", [1, [CALL, "g", [2, 3]]]]`; `[a, b] at [c]` and `[a, b] at (c)` and `if(c, b, a)` all produce identical `[HSA_ND_SEL, c, b, a]` ASTs; nested selects parse cleanly.
4. **`T18_BILINGUAL_PROG_PASS`:** Multi-function programs written in English (`sq(x) = x * x` / `ask sq(7)`), Devanagari (`कार्यम् sq(x) = x * x` / `पृच्छ sq(7)`), and IAST (`kāryam sq(x) = x * x` / `pṛccha sq(7)`) parse into **identical** ASTs (`ok == 1`, `n_funcs == 1`, `n_asks == 1`, identical body & ask AST).
5. **`T18_PLANTED_FAULTS_PASS`:** Planted invalid programs are refused (`ok == 0`): unlabelled `until(step(x), done)` (`HSA_ERR_STEPPING`), unclosed parenthesis `(1 + 2`, duplicate function definition `f(x)=x\nf(x)=x+1` (`HSA_ERR_DUP_FN`), zero `ask` program (`HSA_ERR_NO_ASKS`), and illegal token `@`.
6. **Law L1 & Stepping Cleanliness:** `hsc_gate.sh src/hsc_ast_parser.hny --libs 1 --pure-lib --orders 12` and `hsc_gate.sh tests/t18_ast_parser_c14.hny --libs 14 --orders 12 --assert-pass` both `ADMITTED` (`0 walls`, `0 choices`); `audit_stepping.sh --strict --c7-check` reports `unlabelled_until=0 status=CLEAN`.
