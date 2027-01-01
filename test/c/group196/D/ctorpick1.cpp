extern "C" int printf(const char *, ...);
struct vtag { int k; vtag() : k(0) {} vtag(int a, int b) : k(a + b) {} };
struct agg { int a, b; };
enum en { e1, e2 };
vtag mk() { return vtag(1, 2); }
namespace ns { struct w { int q = 6; w() {} w(int, int) : q(8) {} }; }
struct elem {
  int v; elem(vtag t) : v(10 + t.k) {} elem(agg a) : v(a.a + a.b) {} elem(ns::w x) : v(x.q) {} elem(en) : v(77) {} elem(long) : v(88) {} elem(const char *) : v(99) {} elem(int *) : v(55) {}
  template <class U> explicit elem(U &&u) : v(1000 + (int) u) {} };
template <class T> struct P : elem { P() : elem(vtag()) {} P(int) : elem(vtag(3, 4)) {} P(char) : elem(vtag{5, 6}) {} P(char, int) : elem(agg{1, 2}) {} P(int, int) : elem(ns::w()) {} P(int, int, int) : elem(ns::w{1, 2}) {} P(int, int, int, int) : elem(mk()) {}
  P(char *) : elem(e2) {} P(char *, int) : elem(3L) {} P(char *, char) : elem(3) {} P(int *) : elem("abc") {} P(int *p, int) : elem(p) {} P(double d) : elem(d) {} P(double, int) : elem(T()) {} P(vtag t) : elem(t) {} P(vtag t, int) : elem(static_cast<vtag &&>(t)) {} };
struct Q { elem a, b, c; elem d = elem(vtag()); elem e = vtag(2, 2); Q() : a(vtag()), b(agg{4, 5}), c(7) {} };
int main() { P<short> a, b(1), c('c'), d('c', 1), e(1, 1), f(1, 1, 1), g(1, 1, 1, 1), h((char *) 0), i((char *) 0, 1), j((char *) 0, 'c'), k((int *) 0), l((int *) 0, 1), m(2.5), n(2.5, 1), o(vtag(9, 9)), p(vtag(8, 8), 1); Q q;
  printf("%d %d %d %d %d %d %d %d\n", a.v, b.v, c.v, d.v, e.v, f.v, g.v, h.v); printf("%d %d %d %d %d %d\n", i.v, j.v, k.v, l.v, m.v, n.v);
  printf("%d %d\n", q.a.v, q.b.v); printf("%d %d %d\n", q.c.v, q.d.v, q.e.v); elem *z = new elem(vtag(7, 7)); printf("%d %d\n", z->v, elem(vtag(1, 1)).v); delete z; return 0; }
