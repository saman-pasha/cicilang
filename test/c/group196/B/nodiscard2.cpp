// [[nodiscard]] through a class's table, a reference, a lambda and on overloads (1.6.196)
[[nodiscard]] int &r();
struct B { [[nodiscard]] virtual int v(); virtual int w(); };
struct D : B { int v() override; [[nodiscard]] int w() override; };
struct G : B { };
struct E { ~E(); [[nodiscard]] E(int); };
int main() {
  r();
  B b; b.v(); B *p = &b; p->v(); p->w();
  D d; d.v(); d.w(); D *q = &d; q->v(); q->w();
  G g; g.v(); G *h = &g; h->v();
  b.B::v(); q->B::v();
  E e(1); E{2};
  auto l = [&] { b.v(); }; l();
}
