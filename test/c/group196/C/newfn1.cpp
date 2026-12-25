extern "C" int printf(const char *, ...);
inline void *operator new(unsigned long, void *p) noexcept { return p; }
struct N { void (*kill)(void *); int k; }; struct K { int (*f)(int); virtual ~K() { } K(int (*g)(int)) : f(g) { } }; struct G : N { int z; };
struct Cv { int v; operator int() const { return v; } }; struct R { int a; int b; }; struct H { Cv c; int k; }; int take(R r) { return r.a * 10 + r.b; }
int main() { N *h = new N{ [](void *) { printf("q\n"); }, 2 }; h->kill(h); delete h; auto l = [](void *) { printf("l "); }; N *i = new N{ l, 3 }; i->kill(i); delete i; K k{ [](int x) { return x + 1; } }; K *q = new K{ [](int x) { return x * 3; } }; printf("%d %d\n", k.f(1), q->f(2)); delete q;
  G *g = new G{ { [](void *) { printf("g\n"); }, 4 }, 5 }; g->kill(g); delete g; N *a = new N[2]{ { [](void *) { printf("a0 "); }, 1 }, { l, 2 } }; a[0].kill(a); a[1].kill(a); delete[] a; printf("\n"); alignas(N) char b[sizeof(N)]; ::new (b) N{ [](void *) { printf("p\n"); }, 6 }; reinterpret_cast<N *>(b)->kill(b);
  Cv c{ 4 }; R *r = new R{ c, c }; printf("%d %d\n", r->a, r->b); delete r; H *m = new H{ { 3 }, c }; printf("%d %d\n", m->c.v, m->k); delete m; R *t = new R[2]{ { c, 1 }, { 2, c } }; printf("%d %d\n", t[0].a, t[1].b); delete[] t; R u = R{ c, 2 }; printf("%d %d %d\n", u.a, take({ 1, c }), take(R{ c, c })); }
