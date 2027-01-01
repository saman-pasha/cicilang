#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
int main(int c, char **v) { struct it a = {1, strdup("a")}, b = {2, strdup("b")}; struct it *p = c > 1 ? &a : &b; struct it t = move(*p); free(t.str); free(a.str); free(b.str); return 0; }
