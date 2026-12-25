#include <stdlib.h>
static void set(int **q) { *q = malloc(4); } static int t[3]; static int *f(void) { int *p = t; set(&p); return p; } int main(void) { int *q = f(); return *q; }
