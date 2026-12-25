// the C library's struct of no tag as a member beside an anonymous struct (1.6.196)
#include <stdlib.h>
#include <stdio.h>
struct W { div_t q; struct { int a, b; }; ldiv_t r[2]; };
int main() { W w = { { 1, 2 }, { 3, 4 }, { { 5, 6 }, { 7, 8 } } }; W v; v.q = div(9, 2); v.a = 0; printf("%d %d %d %ld %d %d\n", w.q.rem, w.a, w.b, w.r[1].rem, v.q.rem, v.a); }
