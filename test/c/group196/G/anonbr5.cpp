// ... of a class with bases, of a template's instance and of a namespace's class (1.6.196)
#include <cstdio>
struct B0 { int x; }; namespace n { struct N { int a; struct { int b, c; }; int d; }; }
struct D : public B0, n::N { struct { int e, f; }; int g; };
template <class T> struct S { T a; struct { T b, c; }; T d; };
struct P { int a; struct { int b; const char *c; }; int d; };
template <class T> int f(S<T> s) { S<T> t = { 1, { 2 }, 4 }; return t.b * 1000 + t.c * 100 + t.d * 10 + s.d; }
int g(P p) { return p.b + p.d; } int g(P p, int k) { return p.b + p.d + k; }
char sb[2] = "s"; struct P2 { int a; struct { int b; int *c; }; const char *d; }; int g2(P2 p) { return p.d[0]; } int g2(P2 p, int k) { return p.d[0] + k; }
struct Un { union { int a; float b; }; struct { int c, d; }; int e; };
int main() { std::printf("%d %d\n", g2({ 1, { 2 }, sb }), g2({ 1, { 2 }, sb }, 1)); Un u = { { 1 }, { 2 }, 3 }; std::printf("%d %d %d %d\n", u.a, u.c, u.d, u.e); S<int> s = { 1, { 2 }, 4 }; n::N z; z = { 1, { 2 }, 4 }; std::printf("%d %d %d\n", f(s), f<int>({ 1, { 2 }, 5 }), z.d); s = { 5, { 6, 7 }, 8 }; std::printf("%d %d\n", s.c, s.d);
  D d = { { 1 }, { 2, { 3 }, 4 }, { 5 }, 6 }; std::printf("%d %d %d %d %d %d %d\n", d.x, d.b, d.c, d.d, d.e, d.f, d.g); P p; p = { 1, { 2 }, 3 }; std::printf("%d %d %d\n", p.d, g({ 1, { 2 }, 3 }), g({ 1, { 2, "x" }, 3 }, 4)); n::N *q = &z; *q = { 7, { 8 }, 9 }; std::printf("%d %d\n", z.c, z.d); }
