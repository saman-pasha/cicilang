extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v + 100) {} };
struct D { S s; int k; }; struct E { int a; S s; int k = 7; ~E() { printf("~E%d ", a); } }; struct P { int a, b; }; struct Q { P p; int c = 3; }; struct R { E e; int z; };
E rb(const E &e) { return {e}; } int f(D d) { return d.s.v + d.k; } int g(E e) { return e.a + e.s.v + e.k; } int h(const E &e) { return e.a + e.s.v; } int q(Q x) { return x.p.a + x.c; } int r(R x) { return x.e.s.v; }
D md() { D d{S(1), 2}; return D{d}; } E me(const E &e) { return E(e); }
int main() {
  D d{S(1), 2}; printf("%d %d %d\n", f(D{d}), f(D(d)), D{d}.s.v);
  { E e{1, S(2)}; printf("%d ", g(E{e})); printf("%d ", h(E(e))); printf("%d ", E{e}.s.v); printf("%d\n", me(e).s.v); E *n = new E{e}; printf("%d ", n->s.v); delete n; E a[1] = {E{e}}; printf("%d\n", a[0].s.v); }
  { E e{1, S(2)}; printf("%d %d\n", g({e}), rb(e).s.v); }
  Q x{{1, 2}, 5}; printf("%d %d %d\n", q(Q{x}), q(Q(x)), Q{x}.c); auto l = [&] { return Q{x}; }; printf("%d %d\n", l().c, md().s.v);
  const Q cx = x; Q y{cx}; static Q z{x}; printf("%d %d\n", y.c, z.c); R w{{1, S(3)}, 4}; printf("%d\n", r(R{w})); struct T : D {}; T t{{S(5), 6}}; D u{t}; printf("%d\n", u.s.v); return 0;
}
