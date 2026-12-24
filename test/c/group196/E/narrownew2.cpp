extern "C" int printf(const char *, ...);
struct A { char a; }; struct C { A a; short s; float f; bool b; }; struct D { long l; double d; const int c; unsigned u; }; struct E2 { int a[3]; int z; };
template <class T, class... X> T *mk(X... x) { return new T{x...}; }
int main() { const int k = 7; int n = 5; long m = 9; A *a = new A{'x'}, *b = new A{k}, *c = new A{(char) n}, *e = new A[2]{{1}, {k}}; C *d = new C{{3}, 4, 2.5, true}; D *f = new D{n, 2.5f, n, 8u}; E2 *g = new E2{{1, 2, n}, 4}; E2 *h = new E2{1, 2, n, 4}; int *i = new int{n}; int *j = new int[2]{n, 4}; A *l = mk<A>('c');
  printf("%d %d %d %d %d %g %ld %d %d %d %d %d %ld\n", a->a, b->a, c->a, e[1].a, d->s, d->f, f->l, g->a[2], h->z, *i, j[1], l->a, m); delete a; delete b; delete c; delete[] e; delete d; delete f; delete g; delete h; delete i; delete[] j; delete l; }
