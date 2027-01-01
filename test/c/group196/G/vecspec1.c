#include <stdio.h>
int __attribute__((vector_size(16))) a, b, *p = &a;
float __attribute__((ext_vector_type(4))) x = {1, 2, 3, 4}, y = {5, 6, 7, 8};
struct S { int __attribute__((vector_size(16))) m, n; int k; };
__attribute__((vector_size(8))) int c, d;
typedef int __attribute__((vector_size(16))) VI, *PV;
int f(int __attribute__((vector_size(16))) v, int w) { return v[1] + w; }
int main(void) { b[1] = 3; VI q = {1, 2, 3, 4}; PV r = &q;
  printf("%zu %zu %zu %zu %zu %zu %zu\n", sizeof a, sizeof b, sizeof *p, sizeof(struct S), sizeof c, sizeof d, sizeof *r);
  printf("%zu %d %g\n", sizeof(int __attribute__((vector_size(16)))), f((int __attribute__((vector_size(16)))){1, 2, 3, 4}, 5), (double)(x + y).z);
  int __attribute__((vector_size(16))) *g(int); printf("%zu\n", sizeof *g(1));
  return 0; }
