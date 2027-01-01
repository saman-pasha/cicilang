// ... each cast's, a base's, a lambda's capture, an auto's (1.6.214)
extern "C" int printf(const char *, ...); struct P { int v; }; struct B { int b; }; struct D : B { int v; D(int x) : v(x) { b = x; } }; struct S { int v = 1; S() = default; S(const S &o) : v(o.v + 100) {} };
int rd(const P &a, P &b) { b.v = 50; return a.v; }
int main() { P p{5}; D d(1); S s; const P &a = static_cast<P>(p), &b = (P)p; const D &e = static_cast<D>(d), &f = (D)d; const B &g = B(d), &h = static_cast<B>(d), &i = (B)d; const S &j = S(s), &k = (S)s; const int &m = (int)p.v; const P &q = true ? P(p) : p; p.v = 9; d.v = 8; d.b = 7; s.v = 6;
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", a.v, b.v, e.v, f.v, g.b, h.b, i.b, j.v, k.v, m, q.v); printf("%d %d\n", rd((P)p, p), rd(static_cast<P>(p), p)); auto x = P(p); x.v++; auto l = [y = P(p)]() mutable { y.v += 2; return y.v; }; printf("%d %d %d\n", x.v, l(), p.v); }
