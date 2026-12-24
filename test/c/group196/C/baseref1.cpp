extern "C" int printf(const char *, ...);
struct A { int a; }; struct B { int b; }; struct D : A, B { int d; }; struct E : D { int e; };
struct V { virtual int v() { return 1; } int x = 7; }; struct W : A, V { int v() override { return 2; } int w = 8; };
struct H { B &b; const B &c; H(D &d) : b(d), c(d) {} }; struct G { B &b; };
struct VB { int k = 5; }; struct M1 : virtual VB { int m = 6; }; struct M2 : A, virtual VB { int n = 9; }; struct MM : M1, M2 { int q = 10; };
B *r1(D &d) { return reinterpret_cast<B *>(&d); } D *r2(B *b) { return reinterpret_cast<D *>(b); } D &r3(B &b) { return reinterpret_cast<D &>(b); } int r4(D &d) { return reinterpret_cast<B &>(d).b; }
V &v1(W &w) { return w; } W &v2(V &v) { return static_cast<W &>(v); } const V &v3(const W &w) { return w; } VB &v4(MM &m) { return m; } M2 &v5(MM &m) { return m; } MM &v6(M2 &m) { return static_cast<MM &>(m); }
W &&v7(V &&v) { return static_cast<W &&>(v); } B &c1(int c, D &d, E &e) { return c ? static_cast<B &>(d) : static_cast<B &>(e); } B &c2(D &d) { return (d.a = 5, d); } B &c3(E &e) { return e; }
template <class T> struct Base { T &self() { return static_cast<T &>(*this); } int get() { return self().val(); } }; struct Pad { long pad = 3; }; struct Der : Pad, Base<Der> { int y = 21; int val() { return y; } };
int main() {
  D d; d.a = 1; d.b = 2; d.d = 3; E e; e.a = 11; e.b = 12; e.d = 13; e.e = 14; W w; w.a = 4; MM m; m.a = 30;
  H h(d); G g{ d }; B &b = d;
  printf("%d %d %d\n", h.b.b, h.c.b, g.b.b);
  printf("%d %d %d %d\n", (void *)r1(d) == (void *)&d, (void *)r2(&b) == (void *)&b, (void *)&r3(b) == (void *)&b, r4(d));
  printf("%d %d %d %d %d\n", v1(w).x, v1(w).v(), v2(v1(w)).w, v3(w).x, v2(v1(w)).a);
  printf("%d %d %d %d\n", v4(m).k, v5(m).n, v6(v5(m)).q, v7(static_cast<V &&>(w)).w);
  printf("%d %d %d %d\n", c1(1, d, e).b, c1(0, d, e).b, c2(d).b, c3(e).b);
  Der x; printf("%d %d\n", x.get(), x.self().y); B &&rr = static_cast<D &&>(d); printf("%d\n", rr.b); const B &cr = D(d); printf("%d\n", cr.b);
  static_cast<B &>(d).b = 40; static_cast<D &>(b).a++; printf("%d %d %d\n", d.a, d.b, (static_cast<D &>(b)).d); B cp = static_cast<B &>(e); printf("%d\n", cp.b);
}
