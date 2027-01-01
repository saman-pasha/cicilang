// ... in C++, and a binding by auto && over a call that gives a reference (1.6.214)
extern "C" int printf(const char *, ...);
struct D { int a; int b : 3; unsigned c : 5; bool e : 1; }; D gd{4, 1, 2, false}; D &gr() { return gd; }
int main() { D d{1, -2, 31, true}; int x = d.b = 5; int y; y = (d.b = 6); int z = (d.c = 40); int w = d.b += 9; int v = ++d.c; int u = d.c++; int t = (d.b = 5) + 1; printf("%d %d %d %d %d %d %d\n", x, y, z, w, v, u, t);
  auto &&[p, q, r, s] = gr(); p = 9; q = 3; printf("%d %d\n", gd.a, gd.b); auto &[p2, q2, r2, s2] = gr(); q2 = 2; printf("%d\n", gd.b); int k = d.a = d.b = 7; printf("%d %d\n", k, d.a); }
