extern "C" int printf(const char *, ...);
namespace lib { struct S { int v; int go() { printf("%s\n", __PRETTY_FUNCTION__); return v; } }; int f(S s) { return s.v; } template <class T> struct B { T t; int go() { printf("%s\n", __PRETTY_FUNCTION__); return t; } }; template <class T> int g(B<T> b) { return b.t * 2; } } int f(int x) { return x; }
using lib::S; using lib::B;
struct A { int a; }; namespace n { struct A { int b; }; int k(A a) { return a.b; } } int k(A a) { return a.a + 100; }
int main() { S s{3}; B<int> b{4}; A a{5}; n::A na{6}; int r = f(s) + g(b) + s.go() + b.go(); printf("%d %d %d\n", r, k(a), k(na)); return 0; }
