#include <cstdio>
struct A { int a; }; struct B { int b; }; struct D : A, B { int d; }; struct E : D { int e; };
int g1(B &rb) { D &rd = static_cast<D &>(rb); return rd.a; }
int g2(B &rb) { return static_cast<D &>(rb).a; }
D &g4(B &rb) { return static_cast<D &>(rb); }
D &g5(B &rb) { return (D &)rb; }
E &g6(B &rb) { return static_cast<E &>(rb); }
const D &g7(const B &rb) { return static_cast<const D &>(rb); }
D &g8(B *p) { return static_cast<D &>(*p); }
D &&g9(B &&p) { return static_cast<D &&>(p); }
D *g10(B *p) { return static_cast<D *>(p); }
E *g11(B *p) { return (E *)p; }
int g12(B &rb) { E &e = static_cast<E &>(rb); return e.e; }
int g13(B *rb) { return static_cast<D *>(rb)->a; }
void g14(B &rb) { static_cast<D &>(rb).a = 77; (*static_cast<D *>(&rb)).d = 5; }
const B &g15(const D &d) { return d; }
B &g16(D &d) { return static_cast<B &>(d); }
int g17(D &d) { return static_cast<B &>(d).b; }
D g18(B &b) { return static_cast<D &>(b); }
int g19(B &b) { const D &y = ({ static_cast<D &>(b); }); D o = { 5 }; D &z = y.a ? static_cast<D &>(b) : o; D *w = &(y.a ? static_cast<D &>(b) : o); return y.a + z.a + w->a + (y.a ? o : static_cast<D &>(b)).a; }
int main() {
  E e; e.a = 1; e.b = 2; e.d = 3; e.e = 4; B &b = e;
  std::printf("%d %d %d %d %d\n", g1(b), g2(b), g4(b).a, g5(b).a, g6(b).e);
  std::printf("%d %d %d %d %d\n", g7(b).a, g8(&e).a, g9(static_cast<B &&>(b)).a, g10(&b)->a, g11(&b)->e);
  std::printf("%d %d %d %d %d\n", g12(b), g13(&b), g15(e).b, g16(e).b, g17(e));
  g14(b); std::printf("%d %d %d %d\n", e.a, e.d, g18(b).a, g19(b));
}
