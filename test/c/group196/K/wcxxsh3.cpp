namespace { int an; }
namespace a { namespace b { int q; int f() { int q = 1; return q; } } inline namespace v1 { int iv; } int g() { int iv = 2; return iv; } }
int g() { int an = 1; return an; }
typedef int T; using U = int;
void t() { typedef long T; T x = 1; (void)x; { using U = char; U y = 1; (void)y; } { typedef char x; x z = 1; (void)z; } }
enum { E1, E2 };
int e() { enum { E1 = 5 }; { enum { E1 = 6 }; } return E1; }
int e2() { int E2 = 1; return E2; }
struct A { int x, y; static int s; enum { Q }; A(int x, int y) : x(x) { y = 2; this->y = y; x++; } A(int x); ~A() { int y = 1; (void)y; } int m(int s) const; int n(int x) const { return x; } static int sm(int x); int l() { auto k = [=] { int x = 1; return x + y; }; auto j = [this](int y) { return y; }; auto i = [](int y) { return y; }; return k() + j(1) + i(2); } };
A::A(int x) : x(x) { x = 1; }
int A::m(int s) const { int x = s; { int Q = 1; x += Q; } return x; }
int A::sm(int x) { return x; }
template <class T1> struct G { T1 v; T1 get(T1 v) { return v; } template <class U1> U1 h(U1 v) { return v; } };
int gg() { G<int> g{1}; return g.get(1) + g.h(2); }
struct B : A { using A::A; int bx; int f(int x, int bx) { return x + bx; } struct N { int bx; int f(int bx, int y) { return bx + y; } }; };
struct V { struct { int an1; }; union { int un; }; int f(int an1, int un) { return an1 + un; } };
int ff(int a, int b) { auto l = [=](int c) { auto m = [&](int a) { return a + b; }; return m(c) + a; }; struct L { int f(int a) { return a; } }; return l(1) + L().f(b); }
int st() { static int a; { static int a; return a; } }
int z1 = 0, z2 = [](int z1) { return z1; }(1);
int fnn(); int k1() { int fnn = 1; return fnn; } int k2() { int k2 = 1; int st = k2; return st; }
int tr() { int e = 1; try { int e = 2; (void)e; } catch (int x) { int e = x; (void)e; } catch (...) { int x = e; (void)x; } return e; }
