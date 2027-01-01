#define MS __attribute__((ms_abi))
int MS f(int, double); int g(int a, double b) { return a + (int)b; }
typedef int (MS *msp)(int, double); using msu = int (MS *)(int, double);
struct ops { msp a; int (*b)(int, double); msu c; } o = { f, g, f };
int MS f(int a, double b) { return a * 10 + (int)b; }
int call(int MS (*p)(int, double)) { return p(1, 2.0); }
template <class F> int ap(F fn) { return fn(2, 3.0); }
template <class R, class... A> int kind(R (*)(A...)) { return 1; }
struct S { int MS m(int a, double b) { return a + (int)b + k; } static int MS s(int a, double b) { return a - (int)b; } int k; };
extern "C" int printf(const char *, ...);
int main() { msp t[2] = { f, nullptr }; auto q = &f; msp e = S::s; S s{5}; auto l = [](int a, double b) { return a + (int)b; }; int (*lp)(int, double) = l;
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", o.a(1, 2), o.b(1, 2), o.c(3, 4), call(f), t[0](5, 6), q(7, 8), ap(f), ap(g), e(9, 1), s.m(1, 2), lp(1, 1)); return kind(g) - 1; }
