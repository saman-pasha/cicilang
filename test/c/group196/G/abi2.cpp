// the registers of C++'s arguments, read by functions of plain words: empty classes take none, a pointer to member function goes whole (1.6.196)
extern "C" int printf(const char *, ...);
struct Em { }; struct Em2 { int : 5; }; struct D1 : Em { long a; }; struct alignas(8) E8 { }; struct T8 { E8 e; long x; }; struct T9 { E8 e; double x; }; struct NU { [[no_unique_address]] Em e; double d; }; struct S { int a; int f() { return a; } };
typedef int (S::*PF)();
static long w(long a, long b, long c, long d) { return (int)a * 1000 + (int)b * 100 + (int)c * 10 + (int)d; }
static double v(double a, double b, double c, double d) { return a * 1000 + b * 100 + c * 10 + d; }
static long st(long, long, long, long, long, long f, long g, long h) { return f * 100 + (g != 0) * 10 + h; }
static long rw() { return 7; }
template<class T> T as(long (*f)(long, long, long, long)) { return reinterpret_cast<T>(f); }
int main() {
  D1 d1; d1.a = 3; T8 t8; t8.x = 4; T9 t9; t9.x = 5; NU nu; nu.d = 6; PF pf = &S::f; S s = { 9 };
  printf("%ld %ld %ld\n", as<long (*)(Em, int, Em2, int, int, int)>(w)(Em(), 1, Em2(), 2, 3, 4), as<long (*)(D1, int, int, int)>(w)(d1, 4, 5, 6), as<long (*)(T8, int, E8, int, int)>(w)(t8, 5, E8(), 6, 7));
  printf("%g %g\n", reinterpret_cast<double (*)(T9, double, double, double)>(v)(t9, 6, 7, 8), reinterpret_cast<double (*)(NU, double, Em, double, double)>(v)(nu, 7, Em(), 8, 9));
  printf("%ld %d\n", reinterpret_cast<long (*)(int, int, int, int, int, PF, int)>(st)(1, 2, 3, 4, 5, pf, 6), (s.*pf)());
  printf("%ld %ld\n", reinterpret_cast<D1 (*)()>(rw)().a, reinterpret_cast<T8 (*)()>(rw)().x); return 0; }
