struct K { int v; K(); K(int); K(const K &); int get() const; K &operator+=(int); };
struct P { int a, b; };
int by(int); int ref(const int &); int cref(const K &); int byk(K);
struct S {
  int x; K k; P p; int *q; int arr[3]; int &r; int m, n, o, s, t, u, v, w, z;
  S(int &g, int c)
    : x(k.v),
      k(k),
      p{m, 2},
      q(0),
      r(g),
      m(by(n) + ref(o)),
      n(this->s),
      o(k.get() + cref(k)),
      s(p.a + arr[1] + *q),
      t(c ? u : v),
      u(sizeof(w)),
      v(z),
      w(z = 3),
      z(z++) {}
  S(int &g) : r(g), m(r), n(m), o(by(byk(k))) { n = o; }
  S(char *) : m(r), r(m) {}
};
struct D { int a = b; int b = 2; int c = a; D() {} D(int k) : b(k) {} D(long) : D(a) {} };
struct B1 { int e; B1(int); };
struct E : B1 { int f; E() : B1(f), f(e) {} };
struct Out { int a, b; Out(); };
Out::Out()
  : a(b)
{
}
