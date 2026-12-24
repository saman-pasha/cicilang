#include <cstdio>
struct C { int n; C(int x) : n(x) {} C(const C &o) : n(o.n + 10) {} }; struct K { C c; int z; }; struct B { C c; }; struct D : B { int q; };
namespace b1 {
int run() { C c(1); K k{c, 2}; K k2 = k; K k3(k); K k4{k}; std::printf("%d %d %d %d\n", k.c.n, k2.c.n, k3.c.n, k4.c.n); return 0; }
}
namespace b2 {
int f(K k) { return k.c.n; } K g(const K &k) { return k; } K h() { K k{C(5), 3}; return k; } int run() { K k{C(1), 2}; std::printf("%d %d %d\n", f(k), g(k).c.n, h().c.n); K *p = new K(k); std::printf("%d\n", p->c.n); delete p; return 0; }
}
namespace b3 {
struct O { K k; O(const K &x) : k(x) {} }; struct A2 { K a[2]; }; int run() { K k{C(1), 2}; O o(k); O o2 = o; A2 a{{k, k}}; A2 b = a; std::printf("%d %d %d %d\n", o.k.c.n, o2.k.c.n, a.a[1].c.n, b.a[1].c.n); return 0; }
}
namespace b4 {
int run() { K k{C(1), 2}; K arr[2] = {k, K{C(4), 1}}; for (K x : arr) std::printf("%d ", x.c.n); auto l = [k] { return k.c.n; }; std::printf("%d\n", l()); D d{{C(3)}, 4}; D e = d; std::printf("%d\n", e.c.n); return 0; }
}
int main() { b1::run(); b2::run(); b3::run(); b4::run(); return 0; }
