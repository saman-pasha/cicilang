**The preprocessor's conditions and calls (A57 to A60, A62, A63).** `#if` had the reader's constant expression, and one that it did not fold
was false: `#if 2 || 1/0` and `#if 9223372036854775807 + 1 < 0` built another branch than clang's with no word, and `#if 1.0`, `#if "a"`,
`#if 1, 2` built. `pp_eval/2` is an evaluator of its own now, clang's by its precedences: 64 bits, dead operands, clang's 16 errors and 5
warnings. 450 conditions made by chance (10 files) have clang 23's values and words. `A(1, 2)` of `#define A(x) x` was built as 1: a call of
another count of arguments is clang's error, and the name stays an identifier. `_Pragma("pack(pop)")` counts in the run's stack of caps, and
`#embed` before C23 and in C++ has clang's extension warning.
