// the C library's absolute values over an argument of another kind, in C++ (1.6.196)
extern "C" { int abs(int); long labs(long); long long llabs(long long); double fabs(double); float fabsf(float); long double fabsl(long double); }
typedef unsigned U;
enum E { e1 = -1 };
int f(long n, double d, unsigned u, float e, U u2, short s, bool b, long double ld, E en, unsigned char uc, const long cn) {
  int a = abs(n);
  a += abs(d);
  a += abs(u) + abs(u2) + abs(s) + abs(b) + abs(uc) + abs(en) + abs(cn);
  a += fabs(n);
  a += labs(d) + labs(n) + llabs(n) + llabs(u);
  a += fabsf(d) + fabsf(ld) + fabs(e) + fabsl(d);
  a += abs(e) + abs(ld) + __builtin_abs(n) + __builtin_fabs(3) + __builtin_labs(2.5);
  a += abs(-3L) + abs(2.5) + abs(3u);
  return a;
}
template <class T> int g(T t) { return abs(t); }
int h() { return g(3L) + g(2.5); }
int f6() { return __builtin_labs(2.5) + __builtin_abs(3.5) + __builtin_abs(3000000000); } int g6() { int a = 1; a += __builtin_labs(4.5); return a + __builtin_fabs(3) + __builtin_labs(2.5); }
