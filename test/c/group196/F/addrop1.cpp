extern "C" int printf(const char *, ...);
struct Co { int v; Co *operator&() { return nullptr; } const Co *operator&() const { return this; } }; struct S { int v; int operator&() const { return 42; } }; struct Q { int v; }; int operator&(Q &q) { return q.v + 1; } struct N { int v; };
Co mk() { return {1}; } struct H { S s; Co c; int f() { return &s; } };
int main() { Co k{1}; const Co ck{2}; Co *p = &k; printf("%d %d %d\n", p == nullptr, &k == nullptr, &ck == __builtin_addressof(ck)); S s{1}; int i = &s; Q q{4}; int j = &q; printf("%d %d\n", i, j); H h{{1}, {2}}; printf("%d %d %d\n", h.f(), &h.s, &h.c == nullptr); N n{1}; N *pn = &n; printf("%d\n", pn->v); S *ps = &s ? __builtin_addressof(s) : nullptr; printf("%d %d\n", ps->v, &*ps); printf("%d\n", &mk() == nullptr); }
