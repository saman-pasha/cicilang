#include <stdlib.h>
#include <malloc.h>
#include <string.h>
typedef int I; typedef struct { int a[4]; } An;
void *mine(int n) __attribute__((alloc_size(1))); void *mine2(int a, int b, int c) __attribute__((alloc_size(1, 3))); char *mine3(unsigned long) __attribute__((alloc_size(1)));
void f(void) {
  I *a = malloc(1); An *b = malloc(4); const int *c = malloc(3); I *d = mine(2); I *e = mine2(1, 2, 3); long *g = (long *)mine3(4); long *h = (void *)malloc(4); long *i = (long *)(void *)malloc(4);
  int *j = valloc(1), *k = memalign(16, 2), *l = reallocarray(0, 1, 2), *m = pvalloc(1); I *n = (malloc(1)); struct { long x; } *o = malloc(4); int *p = strdup("a"); wchar_t *q = malloc(1); void **r = malloc(4);
  int s[2], *t = alloca(1), *u = __builtin_malloc(1), *v = __builtin_alloca(2); double *w = malloc(-1); double *x = malloc(1); int *y; y = (malloc(1), malloc(2)); y = (int *)malloc(1) + 1; ((int *)malloc(1))[0] = 1; long (*z)[2] = calloc(3, 5);
}
