// THE CLOSURES THAT A HEADER GIVES TO MORE THAN ONE UNIT (1.6.196; Itanium 5.1.8): an inline variable's, a default member
// initializer's, a default argument's of a member function and of a constructor, a constexpr function's, a generic lambda's own closures
// and local class, a member function's defined in its class -- each one definition in the program, with one static local each
#include <cstdio>
template <class F> int call(F f) { return f(); }
inline auto lam = [](int a) { static int n; return n += a; };
struct S { int a = [] { static int n; return ++n; }(); int b = call([] { static int n; return ++n; }); int m(int x = [] { static int n = 10; return ++n; }(), int y = call([] { static int n = 20; return ++n; })) { return x * 100 + y; } S(int k = [] { static int n = 30; return ++n; }()) : c(k) {} int c; int o() { return call([] { static int n = 40; return ++n; }); } };
constexpr int cx(int k) { auto g = [k] { return k + 1; }; return g(); }
inline int gen() { return [](auto a) { struct L { decltype(a) v; int g() { static int n; return ++n + (int)v; } } l{a}; static int z; return l.g() + ++z + [a] { static int n = 50; return ++n + (int)a; }(); }(5); }
namespace n { struct Ag { int a = [] { static int k = 60; return ++k; }(); }; inline int iv = call([] { return 61; }); }
inline int caller(int x) { S s; auto mine = [] { static int n = 70; return ++n; }; return mine() + s.m() + x; }
