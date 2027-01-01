#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
int main(void) { struct it a = {1, strdup("a")}; struct it *p = &a; struct it t = move(*p); free(t.str); free(a.str); return 0; }
