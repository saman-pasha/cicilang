// ... in C (1.6.214)
#include <stdio.h>
struct P { const char *s; int *p; int n; int in[2]; }; static int g = 4;
static struct P mk(int k) { struct P l; l.s = "lit"; l.p = k ? &g : 0; l.n = k; l.in[0] = l.in[1] = k; return l; } static struct P two(void) { struct P l; l.s = 0; l.p = 0; l.n = 2; l.in[0] = 1; l.in[1] = l.in[0] + 1; if (l.n > 1) l.s = "x"; return l; }
int main(void) { struct P a = mk(3), b = two(); printf("%s %d %d %d %s %d\n", a.s, *a.p, a.n, a.in[1], b.s, b.in[1]); return 0; }
