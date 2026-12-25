// what the entry of a handler keeps: an implicit copy that throws nothing, a block that holds a call the check walks as something else
#include <cstdio>
struct P { int v; P(int k) : v(k) {} P(const P &o) noexcept : v(o.v) {} P &operator=(const P &o) noexcept { v = o.v; return *this; } }; struct N { P p; int k = 1; N(int k) : p(k) {} };
struct M { int v; M &operator=(const M &o) { if (o.v > 5) throw o.v; v = o.v; return *this; } }; struct H { M m; int k; };
int f(const N &b) { int *p = nullptr; try { p = new int(1); N h = b; *p = h.p.v; delete p; if (h.p.v > 1) throw 4; } catch (int e) { return e; } return 0; }
int g(H &a, const H &b) { int *p = nullptr; try { p = new int(1); { delete p; p = nullptr; a = b; } } catch (int e) { return e; } return a.m.v; }
int h(const N &b) { N h(3); int *p = nullptr; try { p = new int(1); h = b; *p = h.p.v; delete p; if (h.p.v > 1) throw 4; } catch (int e) { return e; } return 0; }
int main() { printf("%d %d %d %d\n", f(N(1)), f(N(2)), h(N(1)), h(N(2))); H a, b; a.m.v = 0; b.m.v = 3; b.k = 1; printf("%d ", g(a, b)); b.m.v = 8; printf("%d\n", g(a, b)); return 0; }
