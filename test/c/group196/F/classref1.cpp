extern "C" int printf(const char *, ...);
struct A { int v; A(int x) : v(x) { printf("+%d ", v); } A(const char *s) : v(s[0]) { printf("+s%d ", v); } A(const A &o) : v(o.v) { printf("c%d ", v); } ~A() { printf("-%d ", v); } };
struct W { int a, b; W(int x, int y = 7) : a(x), b(y) { printf("W%d,%d ", a, b); } ~W() { printf("~W%d ", a); } };
enum E1 { p1 = 3 };
int fi() { printf("fi "); return 12; }
namespace b1 {
int run() { short s = 4; const A &r = s; printf("| %d ", r.v); { A &&q = s; printf("q%d ", q.v); } const A &t = "x"; printf("t%d\n", t.v); return 0; }
}
namespace b2 {
int run() { const A &r(5); const A &q{6}; const A &s = {7}; printf("| %d %d %d\n", r.v, q.v, s.v); return 0; }
}
namespace b3 {
int run() { const W &r = {1, 2}; const W &q{3}; W &&s = {4}; const W &t = 5; W &&u(6); printf("| %d %d %d %d %d\n", r.b, q.b, s.b, t.b, u.b); return 0; }
}
namespace b4 {
int run() { const A &r = fi(); A &&q = fi() + 1; const A &z = true ? 1 : 2; printf("| %d %d %d\n", r.v, q.v, z.v); return 0; }
}
namespace b5 {
int run() { const A &r = p1; E1 e = p1; const A &q = e; double d = 2.5; const A &z = (int)d; printf("| %d %d %d\n", r.v, q.v, z.v); return 0; }
}
namespace b6 {
int run() { for (int i = 0; i < 2; ++i) { const A &r = i; if (i) continue; printf("%d ", r.v); } printf("\n"); return 0; }
}
namespace b7 {
int run() { char b[] = "z"; const A &r = b; const char *p = "y"; const A &q = p; const A &w = p ? p : b; printf("| %d %d %d\n", r.v, q.v, w.v); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); b5::run(); b6::run(); b7::run(); return 0; }
