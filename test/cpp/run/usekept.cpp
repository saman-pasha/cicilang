// Names that a C++ body uses before a later declaration of the same name at file scope, which name something else
// where they stand (1.6.70): a local, a parameter, a structured binding, an init-capture, a catch's and a range-for's
// object, a lambda's parameter, a member and a member access, a friend found by its argument, a class's members in its
// complete class, an out-of-class member's and constructor's names, a namespace's names, a template's dependent call,
// a member template's dependent call, a class's name before a namespace's object of the name, and a format macro's
// arguments declared before it
#include <cstdio>
struct P { int a, b; };
struct names { int a; };
names make(int k) { return names{k}; }
int f_local(int later) { return later + 1; }
int f_bind(P p) { auto [later, y] = p; return later + y; }
int f_cap() { int v = 2; auto l = [later = v]() { return later; }; return l(); }
int f_catch() { try { throw 3; } catch (int later) { return later; } return 0; }
int f_range() { int a[2] = {1, 2}; int s = 0; for (int later : a) s += later; return s; }
int f_lparam() { auto l = [](int later) { return later; }; return l(4); }
struct S { int later; friend int fr(S s) { return s.later + 10; } int f() { return g() + R + T; } int g() { return 3; }
           enum { R = 1 }; static constexpr int T = 2; int h(int z = R) { return z; } };
int f_member(S s) { return s.later + fr(s); }
struct A { A(); int f(); int x; int y; static int k; };
int A::k = 4;
A::A() : x(1), y(x + 1) {}
int A::f() { return x + y + k; }
namespace n { int a = 1; int b = a + 1; int c() { return a + b; } int names = 5; }
template <class T> int f_tmpl(T t) { return later(t); }
struct M { template <class T> int mt(T t) { return later(t) + 1; } };
struct Q {};
int later(int x) { return x; }
int later(Q) { return 9; }
int g(double d) { return (int)d; }   // S::g and A::x before the globals of their names
int x = 11;
int main() {
    S s{5}; A a;
    int k = 3; println("{} {}", k, later(k));
    std::printf("%d %d %d %d %d %d\n", f_local(1), f_bind(P{1, 2}), f_cap(), f_catch(), f_range(), f_lparam());
    std::printf("%d %d %d %d %d\n", f_member(S{5}), s.f(), s.h(), a.f(), n::c());
    std::printf("%d %d %d %d %d %d %d\n", f_tmpl(Q{}), M().mt(Q{}), make(7).a, n::names, later(8), g(2.5), x);
    return 0;
}
