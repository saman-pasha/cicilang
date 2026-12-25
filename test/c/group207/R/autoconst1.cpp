// an auto over a place of a const object, in a const member function, through a reference and a pointer, an array member decayed (1.6.218)
struct S { int x; };
struct B { S v; int a[2]; const S w; int t() const { auto *p = &v; return p->x; } int u() const { auto *p = &a[1]; auto q = &v; const auto *r = &v; return *p + q->x + r->x; } int m() { auto *p = &w; auto q = &w; return p->x + q->x; } };
int f(const S &s) { auto *p = &s; auto q = &s.x; return p->x + *q; }
struct T { int x; int a[2]; }; int g() { const T d{1, {2, 3}}; auto e = d.a + 1; return *e; }
int g2(const T *d) { auto e = &d->x; return *e; }
int main() { B b{{1}, {2, 3}, {4}}; auto c = b; c.v.x = 9; const B d = b; auto e = d.a + 1; auto h = d.v; h.x = *e; const T w{7, {8, 9}}; return b.t() + b.u() + b.m() + f(b.v) + g() + g2(&w) - 25; }
