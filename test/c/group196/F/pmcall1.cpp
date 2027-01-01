extern "C" int printf(const char *, ...);
struct D { int v; D(int k) : v(k) { printf("+%d ", v); } ~D() { printf("~%d ", v); } };
struct F { int k; F(int n) : k(n) {} virtual D vd(int j) { return D(k + j); } D pl(int j) const { return D(k * j); } virtual ~F() {} };
struct G : F { G(int n) : F(n) {} D vd(int j) override { return D(k - j); } };
G g(10); F *pf() { printf("pf "); return &g; } F &rf() { return g; } struct H { F *p; F *operator->() { return p; } F *get() { return p; } };
typedef D (F::*PM)(int); struct T { PM m; D (F::*c)(int) const; }; PM tab[2] = {&F::vd, &F::vd};
int main() { pf()->vd(1); printf("|"); rf().vd(2); printf("|"); H h{&g}; h->vd(3); printf("|"); h.get()->vd(4); printf("|"); G(20).vd(5); printf("|\n");
  PM m = &F::vd; (g.*m)(1); printf("|"); (pf()->*m)(2); printf("|"); (h.get()->*tab[1])(3); printf("|"); T t{&F::vd, &F::pl}; T *q = &t; (g.*t.m)(4); printf("|"); (rf().*q->c)(5); printf("|"); (G(30).*m)(6); printf("|\n");
  int s = (g.*m)(1).v + (g.*q->c)(2).v; printf("%d|", s); { const D &r = (g.*m)(3); printf("in %d ", r.v); } printf("|"); { D &&r = (g.*t.c)(4); printf("in %d ", r.v); } printf("|"); auto a = (g.*m)(5); printf("%d|\n", a.v);
  for (int k = 0; k < 2; (g.*m)(k), k++) printf("a%d ", k); printf("|"); for (int k = 0; k++ < 2; (g.*m)(k)) printf("b%d ", k); printf("|"); s ? (g.*m)(6) : g.pl(7); printf("|"); s == 0 ? (g.*m)(6) : D(3); printf("|"); (void)(g.*m)(8); printf("|"); (g.*m)(9), (g.*m)(8); printf("|"); if ((g.*m)(1).v == 9) printf("y "); printf("|\n"); return 0; }
