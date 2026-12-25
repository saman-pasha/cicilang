// what the merge of the areas' rules had broken (1.6.218): a name used before its declaration beside an argument of any type, a qualified call over an argument with an error, an array member's excess
namespace n { int f(int x) { return later1(x); } int later1(int x) { return x + 1; } int g(int, int); int h(int, ...); }
struct S { template <class T> T ident(T t) { return t; } int f() { int k = 1; return ident(later2(k)); } };
int later2(int x) { return x; }
struct T { int a; };
int f1() { int i = 3; return n::g(1, T(4).a) + n::h(2, ((T)i).a); }
struct A { int a[2]; A() : a{1, 2, 3} { } };
struct F { friend int fr(const F &); friend int fd(const F &) { return 1; } }; int f2(F &q) { return fr(q) + fd(q); }
int f3() { return fd(1); }
int f4() { return fr(2); }
int f5() { int z = fd; return z; }
