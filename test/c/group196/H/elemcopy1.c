#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static struct vec g; static own struct it *h;
static struct it take(int i) { return move(g.items[i]); }
int main(void) { h = calloc(2, sizeof *h); g.items = calloc(2, sizeof *g.items); if (!h || !g.items) return 1; h[1].str = strdup("a"); g.items[0].str = strdup("b"); struct it t = move(h[1]); struct it u = take(0); printf("%s%s\n", t.str, u.str); free(t.str); free(u.str); h[0] = move(g.items[1]); free(h[0].str); free(h); h = NULL; free(g.items); g.items = NULL; return 0; }
