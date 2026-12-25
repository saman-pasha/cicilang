#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static struct vec g;
static void f(void) { struct vec *l = &g; struct it t = l->items[1]; free(t.str); }
int main(void) { g.items = calloc(2, sizeof(struct it)); if (!g.items) return 1; g.items[1].str = strdup("a"); f(); free(g.items[1].str); free(g.items); return 0; }
