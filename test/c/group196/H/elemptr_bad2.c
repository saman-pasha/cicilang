#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
int main(void) { own struct it *v = calloc(2, sizeof *v); if (!v) return 1; v[1].str = strdup("a"); struct it *x = &v[1]; char *b = x->str; struct it t = move(*x); free(t.str); puts(b); free(v[1].str); free(v); return 0; }
