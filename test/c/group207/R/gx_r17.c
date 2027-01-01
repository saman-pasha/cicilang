int printf(const char *, ...);
int f(long l) { switch (l) { case -0x1000000000000000: return 1; case -9223372036854775807: return 2; case -0x7ffffffffffffff0: return 3; case 0x7ffffffffffffff0: return 4; case -2305843009213693953 ... -2305843009213693950: return 6; } return 5; }
enum : long { A = -0x1000000000000001, B = -0x7fffffffffffffff } ;
struct S { int a; unsigned long b; union { long c; char d; } u; long e : 62; long f[2]; } s = {1, -0x154f354209e94255, {-0x154f354209e94255}, -0x154f354209e94255, {-0x7fffffffffffffff, 2}};
struct { struct S s[1]; } t = {{{1, -0x154f354209e94255, {-0x154f354209e94255}, -0x154f354209e94255, {[1] = -0x7fffffffffffffff}}}};
_Static_assert(-0x7fffffffffffffff < 0, ""); _Static_assert(A == -0x1000000000000001, "");
double d = -0x7fffffffffffffff; float fl = -0x1000000000000001; long double ld = -0x7fffffffffffffff; _Bool bb = -0x7fffffffffffffff;
int main(void) { printf("%d %d %d %d %d %d\n", f(-0x1000000000000000), f(-9223372036854775807), f(-0x7ffffffffffffff0), f(0x7ffffffffffffff0), f(3), f(-2305843009213693952));
  printf("%ld %ld %lx %lx %lx %lx %lx %lx %lx %lx %lx\n", (long)A, (long)B, s.b, s.u.c, (long)s.e, s.f[0], t.s[0].b, t.s[0].u.c, (long)t.s[0].e, t.s[0].f[0], t.s[0].f[1]); printf("%a %a %La %d\n", d, fl, ld, bb); return 0; }
