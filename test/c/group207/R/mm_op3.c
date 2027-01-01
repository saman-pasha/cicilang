#include <stdlib.h>
int *dang(int n) { int *r = NULL; { int t = n; int *p = &t; if (*p > 3) r = p; } { int *t = malloc(4); *t = 3; free(t); } return r; }
