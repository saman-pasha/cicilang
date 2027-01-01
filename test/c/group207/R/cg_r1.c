int printf(const char *, ...); int puts(const char *);
static long d1 = (int *)8 - (int *)0; static int *e1 = (int *)8 + 1; static long f1 = (long)((int *)8 + 1);
int go1(void) { printf("%ld %ld %ld\n", d1, (long)e1, f1); return 0; }
struct s2 { int a2, b2[3]; struct { char c2; short d2; } e2; };
enum { K2 = (long)&((struct s2 *)0)->b2[2] };
_Static_assert((unsigned long)&((struct s2 *)0)->b2 == 4, "x");
struct t2 { int f2 : (int)(long)&((struct s2 *)0)->b2; };
int f2(int k2) { switch (k2) { case (int)(long)&((struct s2 *)0)->b2[1]: return 1; } return 0; }
char *p2 = (char *)&((struct s2 *)0)->b2[1];
int *q2 = &((struct s2 *)0)->b2[2] + 1;
long z2 = (char *)&((struct s2 *)0)->b2 - (char *)0;
int i2 = (int)(long)&((struct s2 *)0)->b2;
long w2 = (long)&(*(struct s2 *)0).e2.d2 + (long)(((struct s2 *)16)->b2 + 1);
#define OFF2(t2, m2) ((unsigned long)((char *)&((t2 *)0)->m2 - (char *)0))
unsigned long u2 = OFF2(struct s2, e2.d2);
int go2(void) { static long l2 = (long)&((struct s2 *)8)->b2; int a2[OFF2(struct s2, e2.c2)]; printf("%d %d %ld %ld %ld %d %ld %ld %zu %lu\n", K2, f2(8), (long)p2, (long)q2, z2, i2, w2, l2, sizeof a2, u2); return 0; }
int f3(int a3) { return a3; } int x3; int arr3[4]; struct s3 { int k3, m3; } g3 = { 1, 2 };
int (*p3)(int) = *f3; long d3 = (long)&f3; int (*r3)(int) = **f3; int (*s3)(int) = &*f3; unsigned long e3 = (unsigned long)*f3; long y3 = (long)&x3 + 4; long y2_3 = 8 + (long)arr3 - 4; long y3_3 = (long)(arr3 + 1) + 4; unsigned long long y4_3 = (unsigned long long)&g3.m3 - 4;
int *a1_3 = &(&g3)->m3, *a2_3 = &(*&g3).m3, *a3_3 = &*&x3, *a4_3 = &arr3[1] + 1, *a5_3 = &*(arr3 + 2), *a6_3 = &(arr3 + 1)[2]; char *a7_3 = (char *)&(&g3)->m3 + 1; int (*a8_3)[4] = &*&arr3; int *a9_3 = *&arr3; int *a10_3 = &(*&arr3)[1];
int go3(void) { static int *l1_3 = &(&g3)->m3, *l2_3 = &*(arr3 + 1);
  printf("%d %d %d %d %d %ld %ld %ld %ld\n", p3 == f3, d3 == (long)f3, r3 == f3, s3 == f3, e3 == (long)f3, y3 - (long)&x3, y2_3 - (long)arr3, y3_3 - (long)arr3, (long)y4_3 - (long)&g3);
  printf("%d %d %d %ld %ld %ld %ld %d %d %ld %d %ld\n", *a1_3, *a2_3, a3_3 == &x3, a4_3 - arr3, a5_3 - arr3, a6_3 - arr3, a7_3 - (char *)&g3, a8_3 == &arr3, a9_3 == arr3, a10_3 - arr3, *l1_3, l2_3 - arr3); return 0; }
const int a4[2] = { 1, 2 }; int b4 = a4[1]; const int k4 = 3; int c4 = k4; const struct { int x4; int y4[2]; } st4 = { 1, { 2, 3 } }; int e4 = st4.x4 + st4.y4[1]; const double dd4 = 2.5; double e2_4 = dd4 * 2; static const char str4[] = "abc"; char ch4 = str4[1]; const int m4[2][2] = { { 1, 2 }, { 3, 4 } }; int e3_4 = m4[1][0]; const int *const pp4 = &a4[1]; int e4_4 = *&a4[0]; int e5_4 = (&st4)->x4;
int go4(void) { static int q4 = a4[0] + 1; return b4 + c4 + e4 + (int)e2_4 + (ch4 == 'b') + e3_4 + q4 + e4_4 + e5_4; }
const int a5[3] = { [2] = 5 }; const int n5 = 7; int b5[] = { a5[2], n5, a5[0], -n5 }; long l5 = n5 + 1; unsigned u5 = a5[2] * 2u; int t5 = n5 > 3 ? a5[2] : 0; const int w5 = n5; int x5 = w5;
int go5(void) { return b5[0] * 10 + b5[1] + b5[2] + b5[3] + l5 + u5 + t5 + x5; }
const double dt6[3] = { 1.5, 2.5 }; double d6 = dt6[1] * 2; float fz6 = dt6[2]; const char *const names6[] = { "a", "bc" }; const char *p6 = names6[1]; const struct { double x6; const char *n6; int *q6; int a6[2]; } st6 = { 3.5, "zz", 0, 4, 5 }; double d2_6 = st6.x6 + 1; const char *p2_6 = st6.n6; int *q2_6 = st6.q6; int e6 = st6.a6[1]; int g6; int *const gp6[] = { &g6, &g6 + 0 }; int *gq6 = gp6[1]; int k6 = sizeof(dt6) / sizeof(dt6[0]);
int go6(void) { static double sd6 = dt6[0]; printf("%g %g %s %g %s %d %d %d %d %g\n", d6, fz6, p6, d2_6, p2_6, q2_6 == 0, e6, gq6 == &g6, k6, sd6); return 0; }
struct P7 { int x7, y7; }; const struct P7 ps7[2] = { { 1, 2 }, { 3, 4 } }; int a7 = ps7[1].y7; int b7 = (&ps7[0])->x7; int c7 = (ps7 + 1)->x7; const int m7[2][3] = { 1, 2, 3, 4 }; int d7 = m7[1][0] * 10 + m7[1][2]; int e7 = *(m7[0] + 2); int f7 = (*m7)[1]; const char s2_7[2][4] = { "ab", "cde" }; int h7 = s2_7[1][2]; const unsigned char uc7[] = { 200, 1000 }; int i7 = uc7[0]; const signed char sc7[] = "\xff"; int j7 = sc7[0];
int go7(void) { return a7 + b7 + c7 + d7 + e7 + f7 + (h7 == 'e') + (i7 == 200) + (j7 == -1); }
int g8[4] = { 1, 2, 3 }; int *const cp8 = g8 + 1; int *q8 = cp8; int *r8 = cp8 + 1; const char *const s8 = "hey"; const char *t8 = s8; int f8(int x8) { return x8 + 1; } int (*const fp8)(int) = f8; int (*fq8)(int) = fp8; struct n8 { struct n8 *next8; int v8; }; const struct n8 n1_8 = { 0, 5 }; const struct n8 *const pn8 = &n1_8; const struct n8 *pm8 = pn8; int w8 = 0;
int go8(void) { static int *l8 = cp8; int *const lc8 = g8; { int *x8 = lc8; w8 += *x8; } printf("%d %d %s %d %d %d %d\n", *q8, *r8, t8, fq8(1), pm8->v8, *l8, w8); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
}
