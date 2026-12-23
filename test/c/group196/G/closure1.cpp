#include <cstdio>
template <class F> int call(F f) { return f(); }
struct B { virtual int v() = 0; virtual ~B() {} };
template <class T> struct D : B { T t; int v() { static int n; return t.k() + ++n; } };
static int g1 = call([] { return 3; });
static int late() { return call([] { return 1; }); }
static int deep() { return [] { return [] { static int n = 5; return ++n; }(); }(); }
int loc() { struct L { int k() { return 40; } }; static D<L> d; B *b = &d; return b->v(); }
struct Only { int u; }; int other();
int main() { std::printf("%d %d %d %d %d\n", g1, late(), deep(), loc(), other()); std::printf("%d %d %d %d %d\n", g1, late(), deep(), loc(), other()); }
