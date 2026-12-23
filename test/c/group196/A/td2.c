/* ... and its uses after it (1.6.203) */
#include <stddef.h>
#include <stdio.h>
#define ALIGNOF(T) offsetof(struct { char c; T m; }, m)
int a1 = ALIGNOF(int), a2 = ALIGNOF(double), a3 = sizeof(struct tag { int a; });
struct tag t = { 1 };
int f(void) { int k = sizeof(struct loc { char c[3]; }); struct loc l = { "ab" }; { struct loc { int b; } m = { 2 }; k += m.b; } return k + l.c[0]; }
int g(void) { int n = ((struct one { int q; }){ 4 }).q; struct one o = { 5 }; int Z = sizeof(struct in { char x[7]; }); struct in i = { "abc" }; if (sizeof(struct if1 { int a; }) == 4) { struct if1 { char c; } u = { 0 }; Z += u.c; } else Z += sizeof(struct if1 { int b; }); switch (sizeof(struct if1 { int b; }) + Z) case 11: Z = (int)sizeof(struct if1 { int c; }) + 3; struct bd { int b[sizeof(struct bi { short s; })]; } bd = { { 0 } }; struct bi bi = { 0 }; Z += bd.b[1] + bi.s; return n + o.q + Z + i.x[1]; }
int h(void) { for (int i = 0; i < 2; i++) { int z = sizeof(struct lp { int a; }); struct lp p = { z }; if (i) return p.a; } return 0; }
int main(void) { printf("%d %d %d %d %d %d %d\n", a1, a2, a3, t.a, f(), g(), h()); return 0; }
