#include <cstdio>
struct B { int b = 1; }; struct A { int a = 2; };
struct P : A, private B { friend B g(P &p); B *in() { return this; } const B &r() const { return *this; } B v() { return *this; } static B *s(P *p) { return p; } auto l() { return [this] { B *q = this; return q->b; }; } struct N { B *k(P *p) { return p; } }; };
B g(P &p) { return p; }
struct Q : protected B { friend struct F2; };
struct Q2 : Q { B *in2() { return this; } B *in3(Q2 *q) { return q; } B cp() { return *this; } };
struct F2 { B *k(Q *q) { return q; } B v(Q &q) { return q; } };
struct V1 : virtual B { }; struct V2 : virtual B { }; struct VV : V1, V2 { }; struct V3 : private virtual B {}; struct V4 : V3, V1 {};
class Ac { int k = 33; public: virtual ~Ac() {} int id() const { return k; } static int same(const Ac &x) { return x.k; } }; class Pr : private Ac { public: using Ac::same; using Ac::id; int mine() { return same(*this) + id(); } };
struct Us : private A, private B { using B::b; using A::a; int both() { return a + b; } }; struct Me { int m() const { return 6; } }; struct Um : A, private Me { using Me::m; }; struct Em { int e() { return 8; } }; struct Ue : A, private Em { using Em::e; };
template <class T> struct Holder : private T { T &get() { return *this; } T copy() { return *this; } };
int main() {
  P p; Q2 q; VV v; V4 w; F2 f; Holder<B> h; P::N n;
  std::printf("%d %d %d %d %d %d\n", g(p).b, p.in()->b, p.r().b, p.v().b, P::s(&p)->b, p.l()());
  std::printf("%d %d %d %d %d\n", q.in2()->b, q.in3(&q)->b, q.cp().b, f.k(&q)->b, f.v(q).b);
  B *b = &v; const B &c = v; B d = v; B *e = &w; b->b = 7; std::printf("%d %d %d %d\n", c.b, d.b, e->b, n.k(&p)->b);
  std::printf("%d %d %d\n", h.get().b, h.copy().b, ((B *)&p)->b); Us us; Um um; Ue ue; std::printf("%d %d %d %d\n", us.b, us.both(), um.m(), ue.e()); Pr pr; std::printf("%d %d\n", pr.mine(), pr.id());
}
