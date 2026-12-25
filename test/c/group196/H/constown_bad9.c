#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
struct big { int k; struct vec v; };
static void f(const struct big *b) { free(b->v.items[0].str); }
int main(void) { struct big g = {1, {calloc(2, sizeof(struct it)), 2, 2}}; if (!g.v.items) return 1; g.v.items[0].str = strdup("a"); char *b = g.v.items[0].str; f(&g); puts(b); free(g.v.items); return 0; }
