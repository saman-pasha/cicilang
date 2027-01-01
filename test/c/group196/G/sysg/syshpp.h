#include <stdlib.h>
static inline int leakpp(int n) { int *p = (int *)malloc(4); *p = n; return *p; }
static inline int *printpp(int *q) { return q; }
#define FWP 5
