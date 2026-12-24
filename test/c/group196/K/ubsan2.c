/* ... the forms of an index, of a compound assignment, a macro's operands, a braced list's items and a bound (1.6.214) */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct S { int a; int t[4]; }; struct F { int n; int t[1]; }; struct G { int n; int t[]; }; union U { char c[4]; int i; };
typedef int I; typedef struct S ST; enum E { A, B };
#define ADD(a, b) ((a) + (b))
#define IDX(a, i) a[i]
static int g[5]; int gg[2][3];
int a1(int i) { return g[i] + gg[1][i]; }
int a2(struct S *s, int i) { return s->t[i]; }
int a3(struct F *s, int i) { return s->t[i]; }
int a4(int i) { union U u; u.i = 0; return u.c[i]; }
int a5(int i) { int v[i]; v[0] = 1; return v[i]; }
int a6(I x) { return ADD(x, 1); }
int a7(int x) { return IDX(g, x + 1); }
int a8(int *p, int i) { int *q = p + i; q += i; q = q - i; q--; ++q; return *q; }
int a9(int i) { int *q = g + i; return q == g; }
int b1(int x, int y) { int r = x * y - 5; r += x; r -= y; r *= x; r <<= 3; return r; }
int b2(int x) { x <<= 40; return x; }
int b3(int x, int y) { if (y) x %= y; else x /= 7; return x; }
int b4(int *p) { if (*p > 3) return 1; while (p[1]) p[1]--; return *p ? *p : -1; }
void b5(struct S *a, struct S *b) { *a = *b; }
int b6(ST *s) { return s ? s->a + 2147483647 : 0; }
int b7(void) { return 2147483647 + 1; }
int b8(short a, short b) { return a * b; }
int b9(unsigned short a, unsigned short b) { return a * b; }
int c1(int i) { int a[2] = { i + 1, i * 2 }; return a[0] + a[1]; }
int c2(int n) { for (int i = n; i < n + 2; i += 2) { n = i - 3; } do { n++; } while (n + 1 < -5 && n > 0); switch (n + 5) { case 1: n = n * 4; } return n; }
int c3(int x, enum E e) { return x + e + (x > 0 ? x : -x); }
long c4(long x) { return x + 1; } long long c5(long long x) { return x - 1; } __int128 c6(__int128 x) { return x * 2; }
int c7(char *p, int v) { p[v] = (char)v; return p[-1]; }
int main(int c, char **v) {
  a1(4); a1(5); a1(6); struct S s = { 1 }; a2(&s, 4); struct F f[2] = { { 1 } }; a3(f, 1); a4(4); a5(3); a6(2147483647); a7(4);
  a8(g, 1); a9(5); a9(6); b1(100000, 100000); b1(2000000000, 2); b2(1); b3(5, 2); int two[2] = { 1, 0 }; b4(two); b5(&s, &s);
  s.a = 5; b6(&s); b7(); b8(32767, 32767); b9(65535, 65535); c1(2147483647); c2(2147483647); c3(2147483647, B); c4(9223372036854775807L); c5(-9223372036854775807LL - 1); c6((__int128)1 << 126);
  char ch[4] = "ab"; c7(ch + 1, 1);
  return 0; }
