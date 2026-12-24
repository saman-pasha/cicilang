// a call of a function template by a member of a const object and of one that is not, the same words: two calls (1.6.201)
#include <cstdio>
using std::printf;
namespace one {
struct T { template <class... A> int operator()(A &&...) { return 1; } template <class... A> int operator()(A &&...) const { return 2; }
  template <class A> int f(A) { return 1; } template <class A> int f(A) const { return 2; } };
struct F { int operator()() { return 1; } int operator()() const { return 2; } };
template <class X> static int ap(X &x) { return x(); }
template <class X> struct B { X f; template <class... A> decltype(static_cast<X &>(*(X *)0)()) operator()(A &&...) { return ap(f); } template <class... A> decltype(static_cast<const X &>(*(X *)0)()) operator()(A &&...) const { return ap(f); } };
int run() { T t; const T c{}; B<F> b; const B<F> d{}; std::printf("%d %d %d %d %d %d %d %d\n", t(), c(), t(1), c(1), t.f(1), c.f(1), b(), d()); return 0; }
}
namespace two {
struct F { int operator()() { return 1; } int operator()() const { return 2; } };
template <class X> static int ap(X &x) { return x(); }
template <class X> static int aq(X &&x) { return x(); }
struct A { F f; int a() const { return ap(f); } int b() { return ap(f); } int c() const { return aq(f); } template <class T> int d(T) const { return ap(f); } template <class T> int e(T) const { return aq(f); } template <class T> int g(T) { return ap(f); } template <class T> int h(T) const { return ap(this->f); } };
template <class X> struct B { X f; int a() const { return ap(f); } template <class T> int d(T) const { return ap(f); } template <class T> auto e(T) const { return ap(f); } template <class T> decltype(ap(*(X *)0)) i(T) const { return ap(f); } };
int run() { A a; B<F> b; std::printf("%d %d %d %d %d %d %d\n", a.a(), a.b(), a.c(), a.d(1), a.e(1), a.g(1), a.h(1)); std::printf("%d %d %d %d\n", b.a(), b.d(1), b.e(1), b.i(1)); return 0; }
}
namespace three {
struct F { int v; };
struct A { F f; const char *a() const { return __PRETTY_FUNCTION__; } bool c1() const { return __is_same(decltype((f)), const F &); } bool c2() { return __is_same(decltype((f)), F &); } };
template <class X> static int k(X &x) { return sizeof(x) * 0 + 1; }
template <class X> static int k(const X &x) { return 2; }
struct B { F f; int a() const { return k(f); } int b() { return k(f); } int c() const { return k(this->f); } int d() { return k(this->f); } };
int run() { A a; B b; printf("%d %d %d %d %d %d\n", a.c1(), a.c2(), b.a(), b.b(), b.c(), b.d()); return 0; }
}
int main() { return one::run() + two::run() + three::run(); }
