/* gotoloops.c (1.6.103): loops that only a goto enters, whose bodies break or continue -- a while, a do and a for that
   declares no variable --, the new memory of each pass freed: the safe part walks each from the goto's edge, where it
   was `not_checked' */
#include <stdio.h>
#include <stdlib.h>
static int w(int c, int d) { int n = 0; goto in; while (c) { in: n++; if (d) break; c--; } return n; }
static int wc(int c) { int n = 0; goto in; while (c) { in: n++; c--; if (n > 10) continue; } return n; }
static int dw(int c) { int n = 0; goto in; do { in: n++; if (n > 5) break; } while (--c); return n; }
static int fr(int c) { int n = 0, i = 0; goto in; for (i = 0; i < c; i++) { in: n++; if (n == 3) continue; if (n > 4) break; } return n * 10 + i; }
static int mem(int c) {
    int n = 0;
    goto in;
    while (c) { char *q; in: q = malloc(4); if (!q) break; q[0] = (char)n; free(q); n++; if (n > 9) break; c--; if (c == 1) continue; }
    return n;
}
int main(void) {
    printf("%d %d %d %d\n", w(3, 0), w(3, 1), wc(3), wc(20));
    printf("%d %d %d %d\n", dw(3), dw(10), fr(6), fr(2));
    printf("%d %d\n", mem(3), mem(50));
    return 0;
}
