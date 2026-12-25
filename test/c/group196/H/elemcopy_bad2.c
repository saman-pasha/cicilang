#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static struct it f1(struct vec *l) { struct it t = l->items[1]; return t; }
static void f(struct vec *l) { struct it t = f1(l); free(t.str); }
int main(void) { struct vec l = {calloc(2, sizeof(struct it)), 2, 2}; if (!l.items) return 1; l.items[0].str = strdup("a"); l.items[1].str = strdup("b"); f(&l); for (int i = 0; i < l.n; i++) free(l.items[i].str); free(l.items); return 0; }
