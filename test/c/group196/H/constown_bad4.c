#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static void g(struct it *p) { free(p->str); p->str = NULL; }
static void f(const struct vec *l) { g(&l->items[1]); }
int main(void) { struct vec l = {calloc(2, sizeof(struct it)), 2, 2}; if (!l.items) return 1; l.items[0].str = strdup("a"); l.items[1].str = strdup("b"); char *b = l.items[1].str; f(&l); puts(b); for (int i = 0; i < l.n; i++) free(l.items[i].str); free(l.items); return 0; }
