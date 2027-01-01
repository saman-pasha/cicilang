extern "C" int printf(const char *, ...);
class P { int a; public: int b; int g() const { return a; } };
class R { int k = 4; public: int m() const { return k; } };
struct Q { P p; int z; }; struct D : private Q { int w; int s() { return z + p.b; } }; class E {}; class T { static int s; public: int b; }; int T::s = 3;
struct N { N(int x) : v(x) {} int v; }; class H { N n{5}; public: int c = 1; int s() const { return n.v + c; } };
P mk() { return {}; } P mk2(const P &p) { return P(p); } P gp{}; P ga[2] = {}; static P gs = {}; R gr{}; H gh{};
struct W { P p{}; R r{}; H h; int q = 1; }; template <class X> X tm() { return X{}; }
int f(P p, R r = {}) { return p.g() + r.m(); }
int main() { P p{}; P q = {}; P r = P(); P s = P{}; P c{p}; P c2 = {q}; P arr[2] = {}; P arr2[2] = {p, P{}}; P *n = new P{}; P *n2 = new P(); const P cp{};
  R r1{}; R r2 = {}; R r3 = R(); R r4{r1}; Q h{{}, 3}; Q h2 = {p, 4}; Q h3{}; D d{}; E e{}; T t{7}; H hh{}; H h4 = H{}; H h5{h4}; W w{}; W w2 = {p, r1, hh, 9}; int x = 0; auto l = [p, r1] { return p.g() + r1.m(); };
  x += f({}) + f(P{}, {}) + f(p, r2) + mk().g() + mk2(p).b + tm<P>().g() + tm<R>().m();
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", p.g(), q.b, r.g(), s.g(), c.g(), c2.g(), arr[1].g(), arr2[1].g(), n->g(), n2->g(), cp.g());
  printf("%d %d %d %d %d %d %d %d %d %d\n", r1.m(), r2.m(), r3.m(), r4.m(), h.z, h2.z, h3.z + h3.p.g(), d.s(), t.b, x);
  printf("%d %d %d %d %d %d %d %d %d %d\n", hh.s(), h4.s(), h5.s(), w.r.m(), w.h.s(), w2.q, l(), gp.g() + ga[1].g() + gs.g(), gr.m(), gh.s()); delete n; delete n2; }
