#include <stdarg.h>
#include <stddef.h>
#include <string.h>
int printf(const char *, ...); int puts(const char *);
struct s1 { int a1, b1[4]; struct { char c1; int d1[3]; } e1[5]; };
int go1(void) { volatile int i1 = 3; size_t o1 = __builtin_offsetof(struct s1, b1[i1]), p1 = offsetof(struct s1, e1[i1].d1[i1 - 1]), q1 = offsetof(struct s1, e1[i1].c1); int k1 = 1; size_t r1 = offsetof(struct s1, b1[k1++]); return o1 + p1 + q1 + r1 + k1; }
struct s2 { int c2; int a2[3]; }; union u2 { int i2; float f2; };
static int f2(int n2, ...) { va_list ap2; va_start(ap2, n2); int r2 = va_arg(ap2, struct s2).c2; r2 += va_arg(ap2, struct s2).a2[2]; r2 += va_arg(ap2, union u2).i2; r2 += *&(int){ va_arg(ap2, int) }; r2 += (va_arg(ap2, struct s2)).c2; va_end(ap2); return r2; }
int go2(void) { return f2(1, (struct s2){ 5 }, (struct s2){ 1, { 2, 3, 4 } }, (union u2){ 7 }, 9, (struct s2){ 11 }); }
struct s3 { int a3, b3; struct { int x3, y3; } in3; int arr3[3]; };
int go3(void) { struct s3 x3 = { a3: 1, b3: 2, in3: { x3: 3, y3: 4 }, arr3: { [1] = 5 } }; static struct s3 y3 = { b3: 7 }; struct s3 z3 = (struct s3){ b3: 8, 9 }; return x3.b3 + x3.in3.y3 + x3.arr3[1] + y3.b3 + z3.b3 + z3.in3.x3; }
int go4(void) { int x4 = 3; __auto_type *p4 = &x4; __auto_type y4 = 4, *q4 = &y4; const __auto_type *r4 = p4; __auto_type **pp4 = &p4; return *p4 + *q4 + *r4 + **pp4; }
int go5(void) { int n5 = 0; for (_Static_assert(1, ""); n5 < 3; n5++) ; return n5; }
int go6(void) { return __builtin_constant_p("a") + 2 * __builtin_constant_p("abc" + 1) + 4 * __builtin_constant_p((const char *)"x") + 8 * __builtin_constant_p(&"a"[0]) + 16 * __builtin_constant_p(1.5) + 32 * __builtin_constant_p((void *)0) + 64 * __builtin_constant_p(go6); }
enum e7 { X7 }; enum n7 { M7 = -1 };
int go7(void) { return __builtin_types_compatible_p(enum { A7 }, unsigned) + 2 * __builtin_types_compatible_p(enum e7, unsigned) + 4 * __builtin_types_compatible_p(enum n7, int) + 8 * __builtin_types_compatible_p(enum e7, int) + 16 * __builtin_types_compatible_p(enum e7, enum n7) + 32 * __builtin_types_compatible_p(const int, int) + 64 * __builtin_types_compatible_p(int[], int[3]); }
#define P8(a8) do { printf("%zu:", sizeof(a8) / sizeof(int)); for (size_t i8 = 0; i8 < sizeof(a8) / sizeof(int); i8++) printf(" %d", ((int *)a8)[i8]); puts(""); } while (0)
struct s8 { int x8, y8[2]; };
int g1_8[][3] = { [1][1] = 4, 5 }; int g2_8[][3] = { [1][1] = 4, 5, 6 }; int g3_8[][3] = { [1][2] = 4, 5, 6 }; struct s8 g4_8[] = { [1].y8[0] = 1, 2, 3 }; struct s8 g5_8[] = { [1].x8 = 1, 2, 3, 4 }; int g6_8[][2][2] = { [0][1][0] = 1, 2, 3 }; int g7_8[][2] = { 1, [1][0] = 2, 3, 4 };
int go8(void) { P8(g1_8); P8(g2_8); P8(g3_8); P8(g4_8); P8(g5_8); P8(g6_8); P8(g7_8);
  int l1_8[][3] = { [1][1] = 4, 5 }; int l2_8[][3] = { [1][1] = 4, 5, 6 }; int l3_8[][3] = { [1][2] = 4, 5, 6 }; struct s8 l4_8[] = { [1].y8[0] = 1, 2, 3 }; struct s8 l5_8[] = { [1].x8 = 1, 2, 3, 4 }; int l6_8[][2][2] = { [0][1][0] = 1, 2, 3 }; int l7_8[][2] = { 1, [1][0] = 2, 3, 4 };
  P8(l1_8); P8(l2_8); P8(l3_8); P8(l4_8); P8(l5_8); P8(l6_8); P8(l7_8); return 0; }
int go9(void) { struct s9 { int a9; }; { struct s9; struct s9 *p9 = 0; struct s9 { char c9[3]; }; return sizeof *p9; } }
int go10(void) { union s10 { int a10; long b10; }; { union s10; union s10 *p10 = 0; union s10 { char c10[3]; } v10; p10 = &v10; return sizeof *p10; } }
struct s11 { int a11; }; int go11(void) { struct s11; struct s11 *q11; { struct s11 { char c11[5]; } z11; (void)z11; } struct s11 { char k11[7]; } w11; q11 = &w11; return sizeof *q11; }
struct s12 { int a12; }; int f12(void) { struct s12 *p12; struct s12 x12; p12 = &x12; return sizeof *p12; } int go12(void) { struct s12 *o12 = 0; { struct s12; struct s12 *i12 = 0; (void)i12; } return sizeof *o12 + f12(); }
struct s13 { int a13; }; int go13(void) { { struct s13 { int b13, c13; } x13 = { 1, 2 }; struct s13; struct s13 y13 = x13; return y13.c13 + sizeof(struct s13); } }
struct s14 { int a14; }; int go14(void) { char b14[sizeof(struct s14)]; { struct s14 { char q14[9]; }; char c14[sizeof(struct s14)]; b14[0] = sizeof c14; } char d14[sizeof(struct s14)]; { struct s14; struct s14 *p14; struct s14 { char q14[5]; }; char e14[sizeof *p14]; b14[0] = b14[0] * 10 + sizeof e14; } char f14[sizeof(struct s14)]; return b14[0] + sizeof d14 + sizeof f14; }
struct s15 { int a15; };
int go15(void) { struct s15 x15; int n15 = sizeof x15; struct s15 { char c15[9]; } y15; n15 = n15 * 10 + sizeof y15; n15 = n15 * 10 + sizeof x15; n15 = n15 + sizeof(struct s15); return n15 % 251; }
struct s16 { int a16; };
int go16(void) { int n16 = sizeof(struct s16); struct s16 *p16; { struct s16 { char c16[9]; }; n16 = n16 * 10 + sizeof(struct s16); n16 += sizeof *p16; } n16 = n16 * 10 + sizeof(struct s16) + sizeof *p16; return n16 % 251; }
enum e17 { A17 = 1, B17 };
int go17(void) { int n17 = A17; enum e17 x17 = B17; enum e17 { A17 = 5, C17 }; n17 = n17 * 10 + A17; n17 = n17 * 10 + x17 + C17; return n17 % 251; }
typedef int T18;
int go18(void) { T18 a18 = 3; int n18 = sizeof(T18); typedef char T18; T18 b18 = 1; n18 = n18 * 10 + sizeof(T18); { T18 T18 = 2; n18 = n18 * 10 + sizeof(T18) + T18; } n18 = n18 * 10 + sizeof a18 + b18; return n18 % 251; }
struct s19 { int a19; };
int f19(struct s19 *p19) { struct s19 { long q19[2]; struct s19 *n19; } v19 = { { 1, 2 }, 0 }; v19.n19 = &v19; return sizeof *p19 * 100 + sizeof *v19.n19 + p19->a19 + v19.n19->q19[1]; }
int go19(void) { struct s19 o19 = { 3 }; return f19(&o19) % 251; }
_Alignas(int) _Alignas(8) char c20; _Alignas(16) _Alignas(4) int d20; _Alignas(8) _Alignas(16) _Alignas(2) char e20; struct s20 { _Alignas(4) _Alignas(16) char x20; char y20; }; struct s2_20 { char a20; _Alignas(8) _Alignas(4) char b20; };
int go20(void) { _Alignas(32) _Alignas(8) char l20; char f20 __attribute__((aligned20(4), aligned20(16))); _Alignas(4) char g20 __attribute__((aligned20(32))); return __alignof__(c20) + __alignof__(d20) + __alignof__(e20) + sizeof(struct s20) + __alignof__(l20) + __alignof__(f20) + sizeof(struct s2_20) + __alignof__(g20) + (int)((unsigned long)&l20 % 32) + (int)((unsigned long)&d20 % 16); }
_Alignas(16) _Alignas(8) char *p21; struct s21 { _Alignas(8) _Alignas(16) char *q21; char r21; }; _Alignas(8) _Alignas(32) int arr21[3];
int go21(void) { _Alignas(8) _Alignas(32) char *l21; return __alignof__(p21) + sizeof(struct s21) + __alignof__(arr21) + __alignof__(l21) + (int)((unsigned long)&l21 % 32) + (int)((unsigned long)&p21 % 16); }
#define SM22(E22) _Generic(&(__typeof__(E22)){0}, const int *: 'c', int *: 'i', volatile int *: 'v', char *: 'h', const char *: 'k', default: 'd')
const int ci22 = 1; volatile int vi22; int i22; struct s22 { const int m22; int n22; } st22; const struct s22 cst22; const int *p22; int *const cp22; const int f22(void) { return 1; } char ch22; const char kc22;
int go22(void) {
  printf("%c%c%c%c%c%c%c\n", SM22(ci22), SM22((ci22)), SM22(+ci22), SM22((const int)i22), SM22(ci22 + 1), SM22(1 ? ci22 : ci22), SM22((0, ci22)));
  printf("%c%c%c%c%c%c%c\n", SM22(*p22), SM22(p22[0]), SM22(f22()), SM22(st22.m22), SM22(cst22.n22), SM22((&cst22)->n22), SM22(vi22));
  printf("%c%c%c%c%c%c\n", SM22(i22 = ci22), SM22(i22++), SM22(++i22), SM22(*&ci22), SM22(kc22), SM22((const char)ch22));
  __typeof__((const int)5) d22 = 5; d22 = 7; __typeof__(({ const int q22 = 3; q22; })) e22 = 1; e22 = 2; (void)d22; return 0; }
struct s23 { int a23; }; struct s23 g23 = { 5 };
int go23(void) { __auto_type p23 = &g23; __typeof__(g23) x23 = g23; { struct s23 { int a23; } h23 = { 7 }; __auto_type q23 = &h23; x23.a23 += q23->a23; } struct s23 *r23 = p23; __typeof__(*p23) *t23 = r23; { __typeof__(g23) y23 = g23; p23 = &y23; x23.a23 += p23->a23; } return x23.a23 + t23->a23; }
struct s24 { int a24; }; struct s24 g24 = { 5 };
int go24(void) { __auto_type p24 = &g24; { struct s24 { int a24; } h24 = { 7 }; p24->a24 += h24.a24; } return p24->a24; }
struct s25 { int a25; }; struct s25 g25 = { 5 };
int go25(void) { int n25 = 0; { struct s25 { int a25; } h25 = { 7 }; __auto_type q25 = &h25; n25 += q25->a25; } return n25; }
struct s26 { int a26; }; struct s26 g26 = { 5 };
int go26(void) { __typeof__(g26) x26 = g26; { struct s26 { int b26; } h26 = { 7 }; x26.a26 += h26.b26; } return x26.a26; }
struct s27 { int a27; }; struct s27 g27 = { 5 };
int go27(void) { __typeof__(g27) x27 = g27; { struct s27 { int b27; } h27 = { 7 }; __typeof__(h27) i27 = h27; x27.a27 += i27.b27; } return x27.a27; }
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
  printf(" = %d\n", go17());
  printf(" = %d\n", go18());
  printf(" = %d\n", go19());
  printf(" = %d\n", go20());
  printf(" = %d\n", go21());
  printf(" = %d\n", go22());
  printf(" = %d\n", go23());
  printf(" = %d\n", go24());
  printf(" = %d\n", go25());
  printf(" = %d\n", go26());
  printf(" = %d\n", go27());
}
