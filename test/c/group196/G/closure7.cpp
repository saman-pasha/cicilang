extern "C" int printf(const char *, ...);
template <class F> int call(F f) { return f(); }
template <class T> struct Box { T t; int get() { static int n; return ++n; } };
static int late() { return [] { return [] { static int n = 5; return ++n; }(); }(); }
static inline int si() { return [] { return 6; }(); }
inline int inl() { return [] { struct L { int g() { return 7; } }; return L().g(); }(); }
int ext() { struct Loc { int v() { return 8; } }; Box<Loc> b{Loc()}; return b.get() + b.t.v() + call([] { return 1; }); }
inline int inb() { struct Loc { int v() { return 8; } }; Box<Loc> b{Loc()}; return b.get() + b.t.v() + call([] { return 1; }); }
inline auto lam = [](int a) { static int n; return n += a; };
static auto slam = [](int a) { static int n; return n += a; };
constexpr int cx(int k) { return [](int a) { return a + 1; }(k); }
struct S { int a = [] { return 3; }(); int b = call([] { static int n; return ++n; }); int m(int x = [] { return 4; }()) { return x; } int o(int y); S() {} S(int) {} };
int S::o(int y) { return [y] { return y; }() + call([] { return 2; }); }
struct Ag { int a = [] { return 9; }(); };
int df(int x = [] { return 10; }()) { return x; }
inline int idf(int x = [] { return 11; }()) { return x; }
namespace n { inline int k = [] { return 12; }(); int j = [] { return 13; }(); inline int f() { return call([] { return 14; }); } }
namespace { int an() { return call([] { return 15; }); } }
template <class T> T tv() { return [](T t) { struct Q { T t; } q{t}; return q.t; }(T(1)); }
int gen() { return [](auto a) { struct L { int v; int g() { return (int)v; } } l{a}; static int z; return l.g() + ++z + [a] { return (int)a; }(); }(5); }
struct T { static inline int si = [] { return 16; }(); int tm() { return call([] { return 17; }); } };
int count(); int run() { S s, t(1); Ag g; printf("%d %d %d %d %d %d %d %d %d %d %d\n", late(), si(), inl(), ext(), inb(), lam(1) + slam(2), cx(3), s.a + s.b + t.b, s.m() + s.o(2), g.a, df() + idf());
 printf("%d %d %d %d %d %d %d %d\n", n::k, n::j, n::f(), an(), (int)tv<long>(), gen(), T::si, T().tm()); return 0; }
int main() { int r = run(); printf("%d %d\n", r, count()); return 0; }
