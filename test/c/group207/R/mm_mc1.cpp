extern "C" int printf(const char *, ...); struct B { int b = 1; }; struct S : B { int s = 2; S() {} S(int x) : s(x) {} }; struct D : S { int d = 3; }; struct C3 { double v; };
struct K5 { static int f5(bool) { return 1; } static int f5(...) { return 2; } template <class T> static int f5(const T &) { return 3; } static int f5(const D &) { return 4; } };
struct f0 { int w; f0(D) : w(1) {} f0(S &) : w(2) {} f0(S) : w(3) {} }; struct f1 { int w; f1(S &) : w(2) {} f1(S) : w(3) {} }; int g(S &) { return 1; } int g(S) { return 2; } int g(D *) { return 3; }
int main() { C3 c3{1}; long long ll = 2; D d; printf("%d %d%d %d%d\n", K5::f5(c3), f0(ll).w, f1(2).w, g(3), g(ll)); }
