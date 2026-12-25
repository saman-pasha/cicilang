// std::is_constant_evaluated() in each place that is manifestly constant-evaluated, and in what the run time makes ([expr.const]/20; 1.6.218)
#include <cstdio>
#include <type_traits>
constexpr int sq(int x) { return x * x; }
constexpr bool ce() { return std::is_constant_evaluated(); }
constexpr bool cb() { return __builtin_is_constant_evaluated(); }
struct P { int x; double y; }; constexpr P mk(int k) { return P{k, k * 0.5}; }
struct C { int v; bool c; constexpr C(int x) : v(x + 1), c(std::is_constant_evaluated()) {} };
struct CD { int v; constexpr CD(int x) : v(std::is_constant_evaluated() ? x : -x) {} ~CD() {} };
struct S { static int a; static const int b; static inline bool c = ce(); static inline double d = sq(3) * 0.5; };
int S::a = ce() + 1; const int S::b = ce() + 2;
C gc(4); static C gc2 = C(5); CD gcd(6); const C gcc(7); constexpr C gce(8);
thread_local int tl = ce() + 5;
int arr[3] = {ce(), sq(2), cb()};
P gp = mk(ce() + 2);
P gpp = {ce(), sq(3) / 2.0};
int n = 3; int nn = ce() ? n : 7; const int cn = ce() ? n : 8;
template <class T> T tv = ce() + 1; template <int N> struct TS { static int m; }; template <int N> int TS<N>::m = ce() + N;
bool f(bool d = ce()) { return d; }
int main() {
  static int s1 = ce(); static bool s2 = cb(); static P s3 = mk(ce() + 1); static C s4(3); static const int s5 = ce() + 9; static int s6[2] = {ce(), cb()};
  static CD s7(5);
  C l1(1); const C l2(2); constexpr C l3(3); const int l4 = ce(); int l5 = ce(); const bool l6 = ce() && n; const int l7 = ce() ? n : 6;
  P l8 = mk(ce()); constexpr P l9 = mk(ce());
  std::printf("%d %d %d %g | %d %d %d %d %d\n", S::a, S::b, S::c, S::d, gc.c, gc2.c, gcd.v, gcc.c, gce.c);
  std::printf("%d | %d %d %d | %d %g | %d %g | %d %d\n", tl, arr[0], arr[1], arr[2], gp.x, gp.y, gpp.x, gpp.y, nn, cn);
  std::printf("%d %g %d %d\n", tv<int>, tv<double>, TS<4>::m, f());
  std::printf("%d %d %d %g %d %d %d %d %d\n", s1, s2, s3.x, s3.y, s4.c, s5, s6[0], s6[1], s7.v);
  std::printf("%d %d %d %d %d %d %d %d %d\n", l1.c, l2.c, l3.c, l4, l5, l6, l7, l8.x, l9.x);
}
