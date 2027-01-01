extern "C" int printf(const char *, ...);
struct G { int a; char c; };
struct V { virtual int f() { return 1; } int v = 4; };
template <class T> int tf(T x) { struct B { T a; T b; }; struct D : B { T z; int sum() { return this->a + this->b + z; } }; D d; d.a = x; d.b = x; d.z = 1; return d.sum() + sizeof(D); }
int take(G &g) { return g.a; }
int main() {
  struct B { int a; int b[2]; }; struct C { short s; };
  struct D : B, C { int z = 3; int g() { return a + b[1] + s + z; } }; D d{{1, {2, 3}}, {4}}; D e = d; e.a = 10; e = d; d.b[1] = 7;
  struct E : G { int q; E(int x) : G{x, 'c'}, q(x) {} }; E x(5); G &r = x; r.a = 6; const G &k = E(8);
  struct H : V { int f() override { return 2; } } h; V *v = &h;
  struct I : D { int w; } i; i.a = 1; i.w = 2; i.s = 3; B *bp = &i; C *cp = &i; cp->s = 9;
  printf("%d %d %d %d %d %d %d\n", d.g(), e.g(), (int) sizeof(D), take(x), x.q, k.a, v->f() + v->v);
  printf("%d %d %d %d %d %d\n", bp->a, i.s, i.z, (int) sizeof(I), tf(2), tf('b'));
  { struct B { char c; }; struct D : B { char e; } y; y.c = 1; y.e = 2; printf("%d %d\n", (int) sizeof(y), y.c + y.e); }
  auto l = [] { struct M { int m; }; struct N : M { int n; } n; n.m = 3; n.n = 4; return n.m * n.n; }; printf("%d\n", l());
  struct P : private B { int p() { a = 5; return a; } }; P p; printf("%d\n", p.p());
}
