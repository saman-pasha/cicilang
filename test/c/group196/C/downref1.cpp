struct A { int a; }; struct B { int b; }; struct D : A, B { int d; };
struct E : D { int e; };
int g1(B &rb) { D &rd = static_cast<D &>(rb); return rd.a; }
int g2(B &rb) { return static_cast<D &>(rb).a; }
void take(D &d);
void g3(B &rb) { take(static_cast<D &>(rb)); }
D &g4(B &rb) { return static_cast<D &>(rb); }
D &g5(B &rb) { return (D &)rb; }
E &g6(B &rb) { return static_cast<E &>(rb); }
const D &g7(const B &rb) { return static_cast<const D &>(rb); }
D &g8(B *p) { return static_cast<D &>(*p); }
D &&g9(B &&p) { return static_cast<D &&>(p); }
template<class X> struct Crtp { X &self() { return static_cast<X &>(*this); } const X &self() const { return static_cast<const X &>(*this); } };
struct Y : Crtp<Y> { int v = 3; };
int g10() { Y y; return y.self().v; }
#include <cstdio>
void take(D &d) { d.d += 1; }
int main() {
  E e; e.a = 1; e.b = 2; e.d = 3; e.e = 4; B &b = e;
  g3(b);
  std::printf("%d %d %d %d %d\n", g1(b), g2(b), g4(b).d, g5(b).a, g6(b).e);
  std::printf("%d %d %d %d\n", g7(b).a, g8(&e).d, g9(static_cast<B &&>(b)).a, g10());
}
