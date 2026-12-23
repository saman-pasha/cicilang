# Area B: clang's words in C, I: what 1.6.125 and the macros' words leave

- A LITERAL TO ITS CLOSING QUOTE, AND ITS WORDS BY CLANG'S LITERAL PARSERS (B131, B127, B101, B112, B174, B175, B8). `FIRST('', 1) +
  FIRST('', 20)` over `#define FIRST(x, y) y` printed 20 with no word: the native lexer read `''` on to the next quote. A line
  whose tokens hold a quote or a prefix's letter that begins no literal is lexed by the DCG, which takes a literal whole
  whatever it holds (`ccl_odd_lit/2`), and one that nothing closes to the line's end. The words are one walk of the literal
  (`pp_lit_words/2`), held to clang 23 over 17 literals at C17, C23 and C++23: errors for `L'ab'`, `u8'ab'`, `'é'`, `'\u0041'` below
  C23, `\x` with no digit and kin, where the build said `lexical error`, `expected expression`, two false warnings of `'\u0041'` or
  nothing. `test/c/run/uniname.c` names `\N{LATIN CAPITAL LETTER B}` and `\N{NULL}`, which clang takes at C23 alone: it has a `.std` now.
- THE LITERALS WHERE THE MACROS PUT THEM (B60, B61, B62): the driver's walk reads the file's tokens in the preprocessor's mode,
  spelled, with the bodies in place, `#` and `##` done. An argument that a macro drops or makes a string says none, a kept
  constant's word has no note of the argument's level (clang's checkRangesForMacroArgExpansion), an escape's has each.
- `#` AND `##` IN A BODY (B5, B6, B97), THE BODY IN FORCE (B7, B96), WHOLE STATEMENTS (B50): `dr_macro_hash/6`, `dr_tok_file/2`'s file for
  `dr_macro_at/3`, `dr_stmt_window/3`. A `LOG(f, ...)` macro over `printf(f "\n", ##__VA_ARGS__)` said no word of its format.
- A CONTINUED LINE (found with B62): the reader's lexer takes no backslash outside a directive, so the file's tokens that the
  driver reads ended at the first statement written over two lines with one, and every word that they confirm or place was lost
  from there; and the run gave each token of the joined line the first line's number, `__LINE__` too.
- THE PROGRAM'S OWN HEADERS (B57, B58, B59), a comment's end that a backslash splits (B64), a raw string over lines (B65), a logical
  not after `return` (B150). Found beside them: `-w` lost the error of a literal, `"\xfff"`, and the program was built; the
  words of the literals after an `#include` that finds no file were said before the fatal error.
- STALE in the record: B13, B53, B63, B88, B92, B9, B10, B32, B33, B43 (the probes are clang's as they stand).
