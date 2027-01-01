// the writes through a pointer or a reference that a member or a capture is which const does not stop (1.6.214)
#include <cstdio>
#include <vector>
#include <string>
namespace n0 {
struct S { int a; mutable int m; int *q; }; struct K { const S *p; S *w; const S &r; int *const cp; K(S &s) : p(&s), w(&s), r(s), cp(&s.a) {} void g() const { p->m = 1; w->a = 2; *p->q = 3; r.m = 4; *r.q = 5; *cp = 6; w->q[0] = 7; p[0].m++; } void h() { p = w; p++; w->a++; const_cast<S *>(p)->a = 3; } }; int run() { int i = 0; S s{1, 2, &i}; K k(s); k.g(); k.h(); return s.a + s.m + i; }
}
namespace n1 {
int run() { int n = 1; const int *p = &n; int *q = &n; int *const c = &n; auto l = [&] { p = q; *q = 2; *c = 3; p++; }; l(); auto m = [=]() mutable { p = q; *q = 4; *c = 5; q++; }; m(); int a[2] = {1, 2}; auto z = [&a] { a[0] = 3; }; z(); return n + a[0]; }
}
namespace n2 {
template <class T> struct L { struct N { T v; N *n; }; N *h; const N *t; void f() { h->v = 1; h->n = nullptr; t = h; for (N *x = h; x; x = x->n) x->v++; } }; int run() { L<int>::N a{1, nullptr}; L<int> l{&a, nullptr}; l.f(); return a.v; }
}
namespace n3 {
struct B { std::vector<int> v; const std::vector<int> *cv; std::string *s; const int *b; void g() { v[0] = 1; (*s)[0] = 'a'; b = cv->data(); s->push_back('c'); } }; int run() { std::string s = "xy"; B b{{1, 2}, nullptr, &s, nullptr}; b.cv = &b.v; b.g(); return (int)s.size() + b.v[0] + *b.b; }
}
namespace n4 {
struct A { char *b; const char *e; unsigned n; void put(char c) { *b++ = c; b[0] = c; *(b - 1) = c; *b = *e; e = b; *const_cast<char *>(e) = 'q'; (*this).n = 3; this[0].n++; } }; int run() { char x[4] = "abc"; A a{x, "z", 0}; a.put('k'); return x[0] + a.n; }
}
namespace n5 {
struct S { int *const p; int *const *pp; void g() { *p = 1; **pp = 2; } }; int run() { int i; S s{&i, &s.p}; s.g(); return i; }
}
int main() { std::printf("%d %d %d %d %d %d\n", n0::run(), n1::run(), n2::run(), n3::run(), n4::run(), n5::run()); return 0; }
