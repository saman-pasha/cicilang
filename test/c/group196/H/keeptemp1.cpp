// a reference that keeps a call's temporary: its members, copies and address while it lives
#include <cstdio>
#include <cstdlib>
struct S { int v; const char *n; const char *name() const { return n; } const S &me() const { return *this; } int get() const { return v; } };
static S one(int n) { return S{n, "one"}; } static const char *name() { return "nm"; } static int num() { return 4; } static int *nw() { return (int *)std::malloc(4); }
static S g() { const S &r = one(1); return r; } static const char *h() { const S &r = one(2); return r.n; } static const char *h2() { const S &r = one(2); return r.name(); } static const char *k() { const char *const &s = name(); return s; } static int n() { const int &r = num(); return r + 1; } static S g2() { auto &&r = one(5); return r.me(); }
struct W { S s; W(const S &x) : s(x) {} }; static W w() { const S &r = one(6); return W(r); }
int main() { std::printf("%d %s %s %s %d %d %d\n", g().v, h(), h2(), k(), n(), g2().v, w().s.v); int *&&p = nw(); *p = 3; std::printf("%d ", *p); std::free(p); const S &q = one(7); const S *z = &q; S y = q; S *t = new S(q); std::printf("%d %d %d %s\n", z->v, y.v, t->v, q.me().n); delete t; const char *c = q.name(); std::printf("%s\n", c); return 0; }
