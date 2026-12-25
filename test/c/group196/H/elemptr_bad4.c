#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
int main(void) { own struct it *o = calloc(1, sizeof *o); if (!o) return 1; o->str = strdup("o"); struct it *p = o; struct it t = move(*p); free(t.str); free(o->str); free(o); return 0; }
