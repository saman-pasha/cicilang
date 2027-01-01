#include <stdio.h>
typedef float f4 __attribute__((ext_vector_type(4)));
static int two(int *p) { char *q = 5; return nope; }
static int lanes(f4 v) { int a = __builtin_vectorelements(v); return nope2; }
static int warnf(void) { signed char c = 300; printf("%s\n", 5); return c; }
