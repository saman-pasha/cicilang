// ... an array, a record, a reference of a block (1.6.214)
extern "C" int printf(const char *, ...);
static const int tab[3] = {1, 2, 3}; struct R { int k; const char *n; }; static const R rs[] = {{1, "a"}, {2, "b"}};
static const int *f(int k) { for (const auto &o : tab) if (o == k) return &o; return nullptr; }
static const R *g(int k) { for (const R &o : rs) if (o.k == k) return &o; return nullptr; }
static const R *h(int k) { for (int i = 0; i < 2; ++i) { const R &o = rs[i]; if (o.k == k) return &o; } return nullptr; }
static const R *w(int k) { for (const R *p = rs; p != rs + 2; ++p) if (p->k == k) return p; return nullptr; }
int main() { const int *p = f(2); const R *q = g(2), *r = h(1), *s = w(2), *t = w(9); printf("%d %s %s %s %d\n", *p, q->n, r->n, s->n, t == nullptr); }
