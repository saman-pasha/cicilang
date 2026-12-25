// 1.6.214: valid programs beside the rules of a name's path, of an instance's faults, of a class's members and of a private constructor
#include <cstdio>
namespace out { inline namespace v2 { int f(int a) { return a + 2; } int f(int a, int b) { return a + b; } } } namespace al = out;
template <int N> struct G { enum { t = N, v = t + G<N - 1>::v }; }; template <> struct G<0> { enum { v }; };
struct A { enum { x = 5 }; }; template <class T> struct B : A { enum { y = T::x + 1 }; };
struct O { struct P { struct N { int a; }; P::N m; O::P::N n; }; P p; };
class K { K(); ~K(); public: static int s() { return 9; } }; struct D : K { static int h() { return 1; } }; struct H { K k; static int h() { return 2; } };
struct I { virtual int g() { return 1; } virtual ~I() {} }; struct X : virtual I { int g() override { return 20; } }; struct Y : virtual X { int d = 3; };
enum E { e1, e2 }; int over(E) { return 1; } int over(int) { return 2; }
template <class T> struct S { static_assert(sizeof(T) < 8, "small"); T t; }; S<long> *sp; int refs(S<long> &) { return 4; }
int main() {
  int f = out::v2::f(3); std::printf("%d %d %d\n", f, al::f(1, 2), out::f(4));
  std::printf("%d %d %d\n", G<3>::v, B<B<A> >::y, B<A>::x);
  O o = {{{1}, {2}}}; std::printf("%d %d %d %d\n", o.p.m.a, o.p.n.a, D::h() + H::h(), K::s());
  Y y; X x; std::printf("%d %d %d\n", y.g(), ((I &) y).g(), x.g());
  enum E e = e2; const enum E *pe = &e; std::printf("%d %d %d\n", over(e), over(*pe), sp == nullptr);
  return 0; }
