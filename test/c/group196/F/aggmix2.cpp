extern "C" int printf(const char *, ...);
struct S { int a, b; bool operator==(const S &) const = default; }; struct T { S s; int n; }; struct U { union { int i; float f; }; int k; };
struct N { int v; N(int k) : v(k) { printf("N%d ", k); } N(const N &o) : v(o.v) { printf("cN "); } N(N &&o) : v(o.v) { printf("mN "); } ~N() { printf("~N%d ", v); } };
struct G { N n; int k = 3; }; struct H { G g; int z; };
S mk() { return {3, 4}; } G mg(int k) { return {k}; }
S gs{mk()}; T gt{{mk()}, 5}; G gg{mg(6)}; G gh = {mg(7)};
int main() { printf("\n"); S s{mk()}; S s2 = {S{1, 2}}; T t{{S{5, 6}}, 7}; printf("%d %d %d %d\n", s.b, s2.a, t.s.b, gt.s.a); G g{mg(1)}; G g2{G{2}}; printf("%d %d %d\n", g.n.v, g2.k, gg.n.v); H h{{mg(8)}, 4}; H h2{{9}, 5}; printf("%d %d %d\n", h.g.n.v, h2.g.k, h2.z);
  int r = G{4}.n.v + G{5, 6}.k; printf("%d\n", r); const G &rg = G{7}; printf("%d\n", rg.k); (void) sizeof(G{1}); H *ph = new H{{mg(3)}, 2}; printf("%d\n", ph->g.k); delete ph; return 0; }
