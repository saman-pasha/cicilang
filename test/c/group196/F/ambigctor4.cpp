#include <cstdio>
struct E1 { int v; explicit E1(int) : v(1) {} E1(long) : v(2) {} };
struct F1 { int v; explicit F1(int) : v(1) {} };
struct In { int a; In(int x) : a(x) {} In(const char *) : a(-1) {} };
struct D : In { int k = 3; using In::In; D(double) : In(0), k(9) {} };
E1 g = 1;
E1 g2(1);
F1 g3{4};
In g4 = "a";
D d1 = 4, d2("x"), d3 = 2.5;
const In ci = 8;
struct Ho { In a = 3; In b{"q"}; E1 e = 5; Ho() : b(6) {} };
int f(bool b, In i) { return (b ? i : 5).a; }
int main() { Ho h; printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", g.v, g2.v, g3.v, g4.a, d1.a, d2.a, d3.k, ci.a, h.a.a, h.b.a, h.e.v, f(true, 2), f(false, 2)); static In s = 9; static const E1 se = 3; printf("%d %d\n", s.a, se.v); }
