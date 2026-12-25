#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static void f(void) { static own struct it *g; own struct it *t = malloc(sizeof *t); if (!t) return; if (g) free(g->str); free(g); g = move(t); }
int main(void) { f(); f(); return 0; }
