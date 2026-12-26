#include <stdlib.h>
int use(int n) { { int t[2] = {n, n}; n += t[1]; } { int *t = malloc(4); if (!t) return 1; *t = 3; int *q = t; free(q); n += *t; } return n; }
