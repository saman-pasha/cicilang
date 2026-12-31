#include <stdatomic.h>
int printf(const char *, ...);
struct s1 { int x1; } a1 = { sizeof(struct s1) }, *q1 = &((struct s1[]){ 1, 2 })[1];
int go1(void) { return a1.x1 + q1->x1; }
struct s2 { int x2; } a2 = { sizeof(struct s2) };
int go2(void) { return a2.x2; }
struct s3 { int x3; } *q3 = &((struct s3[]){ 1, 2 })[1];
int go3(void) { return q3->x3; }
struct s4 { int x4; } a4 = { 3 }, b4 = { sizeof a4 }, *p4 = &a4, *r4 = &(struct s4){ 5 }; enum e4 { A4, B4 } k4 = B4, m4 = sizeof(enum e4); union u4 { int i4; char c4[8]; } w4 = { sizeof(union u4) }; static struct t4 { struct t4 *n4; int v4; } l4[2] = { { &l4[1], sizeof(struct t4) }, { 0, sizeof(struct { struct t4 x4; char y4; }) } };
int go4(void) { struct z4 { int x4, y4; } i4 = { sizeof(struct z4) }; return a4.x4 + b4.x4 + p4->x4 + r4->x4 + k4 + m4 + w4.i4 + l4[0].n4->v4 + l4[0].v4 + i4.x4; }
typedef struct s5 { int x5; } S5; S5 a5 = { sizeof(struct s5) }; struct o5 { int a5[sizeof(S5)]; } oo5 = { { [sizeof(struct o5) / 16 - 1] = 7 } };
int go5(void) { return a5.x5 + oo5.a5[0] + sizeof oo5; }
struct item6 { int v6; };
int go6(void) { struct item6 it6 = { 3 }, *p6;
  for (; 0 * sizeof(struct { int a6; }); ) ;
  p6 = (__typeof__(*p6) *)&it6;
  return p6->v6; }
struct item7 { int v7; };
int go7(void) { struct item7 it7 = { 3 }, *p7;
  for (; 0 * sizeof(struct { int a7; }); ) ;
  for (p7 = &it7; p7 < &it7; p7 = (struct item7 *)p7) ;
  return p7->v7; }
struct item8 { int v8; };
int go8(void) { struct item8 it8 = { 3 }, *p8;
  for (; 0 * sizeof(struct { int a8; }); ) ;
  { p8 = (__typeof__(it8) *)&it8; }
  return p8->v8; }
struct item9 { int v9; };
int go9(void) { struct item9 it9 = { 3 }, *p9;
  if (sizeof(struct { int a9; }) == 4) for (p9 = &it9; p9 < &it9; p9 = (__typeof__(*p9) *)p9) ;
  return p9->v9; }
struct item10 { int v10; };
int go10(void) { struct item10 it10 = { 3 }, *p10;
  while (0 * sizeof(struct { int a10; })) ;
  for (p10 = &it10; p10 < &it10; p10 = (__typeof__(*p10) *)p10) ;
  for (p10 = &it10; p10 < &it10; p10 = (__typeof__(it10) *)p10) ;
  return p10->v10; }
int f11(int n11, int a11[*][*]);
int f11(int n11, int a11[n11][n11]) { return a11[1][1]; }
int g11(int, int (*)[*]); int g11(int n11, int (*p11)[n11]) { return p11[1][0]; }
int h11(int n11, int a11[*]); int h11(int n11, int a11[n11]) { return a11[n11 - 1]; }
int k11(int n11, int a11[][*]); int k11(int n11, int a11[][n11]) { return sizeof a11[0]; }
int go11(void) { int q11[2][2] = { 1, 2, 3, 4 }; int n11 = 2, v11[n11][n11]; v11[1][1] = 9; return f11(2, q11) + g11(2, q11) + h11(3, q11[0]) + k11(2, q11) + f11(2, v11); }
static int f12(int a12) { return a12; }
int go12(void) { __typeof__(*f12) *p12 = f12; __typeof__(f12) *q12 = f12; __typeof__(&f12) r12 = f12; __typeof__(**f12) *s12 = f12; return p12(3) + q12(1) + r12(1) + s12(1); }
static int f13(int a13) { return a13; }
int go13(void) { return _Generic(*f13, int (*)(int): 1, default: 2) + 0 * f13(1) + _Generic(f13, int (*)(int): 10, default: 20) + _Generic(&f13, int (*)(int): 100, default: 200); }
typedef const int ci14; typedef volatile long vl14; typedef int arr14[3]; typedef const arr14 carr14;
int go14(void) { atomic_llong a14 = 1; ci14 b14 = 1; vl14 c14 = 2; carr14 d14 = { 1 }; const int e14 = 1; _Atomic int g14 = 1; int *const h14 = 0; return _Generic(a14, long long: 1, default: 2) + _Generic(b14, int: 10, default: 20) + _Generic(c14, long: 0, default: 1) + _Generic(d14, const int *: 0, default: 1) + _Generic(e14, int: 0, default: 1) + _Generic(g14, int: 0, default: 1) + _Generic(h14, int *: 0, default: 1) + b14 + (int)a14 + (int)c14 + d14[0] + e14 + g14; }
struct s15 { int k15, a15[3]; }; struct t15 { struct s15 in15; const int m15; volatile int w15; };
int go15(void) { const struct s15 v15 = { 0 }; const struct t15 u15 = { { 1 }, 2, 3 }; const struct s15 *p15 = &v15; volatile struct s15 vs15 = { 0 }; return _Generic(&v15.k15, const int *: 1, default: 2) + _Generic(v15.a15, const int *: 10, default: 20) + _Generic(&u15.in15.k15, const int *: 100, default: 0) + _Generic(&p15->k15, const int *: 5, default: 6) + _Generic(p15->a15, const int *: 5, default: 6) + _Generic(&vs15.k15, volatile int *: 7, default: 8) + _Generic(&u15.w15, const volatile int *: 3, default: 4) + _Generic(v15.k15, int: 1, default: 0) + _Generic(&v15.a15, const int (*)[3]: 9, default: 0) + _Generic(&v15.a15[1], const int *: 9, default: 0); }
struct b16 { unsigned u16 : 3, w16 : 31, f16 : 32; int s16 : 4; unsigned long l16 : 5, m16 : 40; _Bool t16 : 1; unsigned char c16 : 8; unsigned long long q16 : 32; };
#define K16(x16) _Generic((x16), int: 1, unsigned: 2, long: 3, unsigned long: 4, unsigned long long: 5, long long: 6, _Bool: 7, unsigned char: 8, default: 9)
int go16(void) { struct b16 v16 = { 1, 2, 3, -1, 5, 6, 1, 8, 9 }, *p16 = &v16;
  printf("%d%d%d%d%d%d%d%d%d\n", K16(+v16.u16), K16(+v16.w16), K16(+v16.f16), K16(+v16.s16), K16(+v16.l16), K16(+v16.m16), K16(+v16.t16), K16(+v16.c16), K16(+v16.q16));
  printf("%d%d%d%d%d%d%d%d%d\n", K16(-v16.u16), K16(~v16.w16), K16(v16.f16 + 1), K16(v16.s16 + 1u), K16(v16.l16 * 2), K16(v16.m16 - 1), K16(v16.t16 + 0), K16(v16.c16 << 1), K16(v16.q16 | 1));
  printf("%d%d%d%d%d%d%d\n", K16(p16->u16 + p16->w16), K16(1 ? p16->u16 : p16->u16), K16(v16.u16 << 1), K16(v16.u16 / 1u), K16((v16.u16, v16.u16) + 0), K16((v16.u16) + 0), K16((v16.u16 = 2) + 0));
  printf("%d %d %d %zu %zu\n", v16.u16 - 3 < 0, v16.f16 - 4 < 0, -v16.u16 < 0, sizeof(+v16.l16), sizeof(v16.m16 + 0)); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
  printf(" = %d\n", go15());
  printf(" = %d\n", go16());
}
