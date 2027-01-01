extern "C" int printf(const char *, ...);
struct A { int v; A(int x) : v(x) { printf("+%d ", v); } A(const char *s) : v(s[0]) { printf("+s%d ", v); } A(const A &o) : v(o.v) { printf("c%d ", v); } ~A() { printf("-%d ", v); } };
struct W { int a, b; W(int x, int y = 7) : a(x), b(y) { printf("W%d,%d ", a, b); } ~W() { printf("~W%d ", a); } };
enum E1 { p1 = 3 };
int fi() { printf("fi "); return 12; }
namespace b8 {
template<class T> int f(T t) { const A &r = t; return r.v; } int run() { short s = 9; int a = f(s); int b = f("k"); printf("| %d %d\n", a, b); return 0; }
}
namespace b9 {
struct H { int m; int g() { const A &r = m; auto l = [this]() { const A &q = m; return q.v; }; return r.v + l(); } }; int run() { H h{21}; int a = h.g(); printf("| %d\n", a); return 0; }
}
namespace b10 {
typedef const A &CA; using RA = A &&; int run() { int i = 1; CA r = i; RA q = i; const A &a = i, &b = a; printf("| %d %d %d %d\n", r.v, q.v, a.v, &a == &b); return 0; }
}
namespace b11 {
int g(int k) { const A &r = k; if (k > 1) return r.v; throw k; } int run() { int a = g(2); try { g(1); } catch (int e) { printf("e%d ", e); } printf("| %d\n", a); return 0; }
}
namespace b12 {
int run() { int i = 5; const A &r = i; const A *p = &r; i = 8; auto f = [&r]() { return r.v; }; printf("| %d %d\n", p->v, f()); return 0; }
}
namespace b13 {
int run() { if (const A &r = 3; r.v) printf("%d ", r.v); int i = 0; switch (const A &q = i; q.v) { default: printf("d%d ", q.v); } printf("\n"); return 0; }
}
namespace b14 {
int run() { int i = 5; static const A &r = i; i = 6; printf("| %d\n", r.v); return 0; }
}
int main() { b8::run(); b9::run(); b10::run(); b11::run(); b12::run(); b13::run(); b14::run(); return 0; }
