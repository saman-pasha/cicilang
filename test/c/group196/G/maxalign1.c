#include <stddef.h>
#include <stdio.h>
struct B { char c; max_align_t m; }; union U { max_align_t m; char c[3]; }; static max_align_t g; static size_t f(max_align_t m) { return sizeof m + (m.__clang_max_align_nonce1 == 7); }
int main(void) { max_align_t m = { 7, 2.5L }; g = m; printf("%zu %zu %zu %zu %zu\n", sizeof(max_align_t), _Alignof(max_align_t), sizeof(struct B), sizeof(union U), offsetof(struct B, m)); printf("%zu %d %.1Lf\n", f(g), _Generic((max_align_t *)0, long double *: 1, default: 2), g.__clang_max_align_nonce2); return 0; }
