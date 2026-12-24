#include <stdio.h>
typedef int T; typedef float __attribute__((vector_size(16))) V4; enum { N = 16 };
__attribute__((vector_size(16))) int *p1, q1; int __attribute__((vector_size(N))) *p2, a2[2]; 
int __attribute__((vector_size(8))) f1(void) { return (int __attribute__((vector_size(8)))){1, 2}; }
int [[gnu::vector_size(16)]] r2, *r3; __attribute__((aligned(4), vector_size(16))) int r4; static __attribute__((mode(DI), vector_size(32))) int r5;
struct S { int __attribute__((vector_size(16))) *m; T __attribute__((vector_size(16))) n; __attribute__((vector_size(sizeof(int) * 4))) unsigned char c; };
int main(void) { V4 v = {1}; __attribute__((vector_size(32))) T l; const int __attribute__((vector_size(16))) cl = {1, 2, 3, 4}; printf("%zu %zu %zu %zu %zu %zu %d\n", sizeof *p1, sizeof q1, sizeof *p2, sizeof a2, sizeof v, sizeof l, f1()[1] + cl[2]); 
 printf("%zu %zu %zu %zu\n", sizeof r2, sizeof *r3, sizeof r4, sizeof r5[0]); struct S s; printf("%zu %zu %zu %zu\n", sizeof *s.m, sizeof s.n, sizeof s.c, sizeof(int __attribute__((vector_size(64))) *)); return 0; }
