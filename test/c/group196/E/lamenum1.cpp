// a lambda of no written result that returns an enumerator of its body's own unnamed enumeration (1.6.219)
extern "C" int printf(const char *, ...); int f1() { auto l = [] { enum { Aa = 3 }; return Aa; }; return l(); } int f2() { constexpr int k2 = 3; auto l = [] { enum { Bb = k2 }; return Bb; }; return l(); }
int f3() { constexpr int k3 = 3; auto l = [=] { enum { Cc = k3 }; return Cc; }; return l() + 1; } int f4() { constexpr int k4 = 3; enum { Db = k4 }; auto l = [=] { enum { Dc = Db + k4 }; return Dc; }; return l() + Db; }
int f5() { auto l = [](int x) { enum { Ec = 3, Ed = 4 }; if (x) return Ec; return Ed; }; return l(1) * 10 + l(0); } auto f6() { constexpr int k6 = 7; enum { Fb = k6 }; return Fb; }
namespace n { constexpr int nk = 6; struct S { enum { Ga = nk }; int f() { constexpr int k7 = Ga + nk; enum { Gb = k7 }; auto l = [=] { enum { Gc = Gb + k7 }; return Gc; }; return l() + Gb; } }; }
int main() { printf("%d %d %d %d %d %d %d\n", f1(), f2(), f3(), f4(), f5(), (int)f6(), n::S().f()); }
