#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static void f(struct it *q) { struct it *p = q; struct it t = move(*p); free(t.str); }
int main(void) { struct it a = {1, strdup("a")}; f(&a); free(a.str); return 0; }
