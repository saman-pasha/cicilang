#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static struct vec g; static own struct it *h;
static void f(void) { struct it t = h[1]; free(t.str); }
int main(void) { h = calloc(2, sizeof(struct it)); if (!h) return 1; h[1].str = strdup("a"); f(); free(h[1].str); free(h); return 0; }
