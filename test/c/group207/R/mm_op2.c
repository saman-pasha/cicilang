#include <stdlib.h>
int twice(int n) { { int *t = malloc(4); *t = n; n += *t; free(t); } { int *t = malloc(8); t[0] = 4; int *q = t; free(q); free(t); } return n; }
