// a reference bound to a braced list ([dcl.init.list]/3.9, /3.10): a local's, a static's, a file's, an array's, a list's and auto's
#include <cstdio>
#include <initializer_list>
struct S { int k; S(int a) : k(a) {} };
struct V { int n = 0, t = 0; V(std::initializer_list<S> l) { for (const S &s : l) { ++n; t = t * 10 + s.k; } } V(int, int) : n(-1) {} ~V() { std::printf("~V %d\n", t); } };
struct L { int n; L(int a) : n(100 + a) {} L(int a, int b) : n(200 + a + b) {} L(std::initializer_list<int> l) : n((int)l.size()) {} };
struct K { int n; K(int a, int b) : n(a * 10 + b) {} };
struct A { int x, y; }; struct Z { int n = 3; };
const S &gr = {5}; const K &gk = {8, 9}; static const L &gl = {1, 2, 3};
static const S &g() { static const S &r = {8}; return r; } static int f(const L &l) { return l.n; } static int h(V &&v) { return v.t; }
int main() {
    const V &v = {5, 6}; const L &a = {5}; L &&b{1, 2}; const K &k = {1, 2}; K &&m = {3, 4}; std::printf("%d %d %d %d %d\n", v.t, a.n, b.n, k.n, m.n);
    const A &a1 = {5}, &a2 = {1, 2}; A &&a3 = {3, 4}; std::printf("%d %d %d %d %d\n", a1.x, a1.y, a2.y, a3.x, a3.y);
    const int &i = {3}; int &&j{4}; const double &d = {2}; std::printf("%d %d %g\n", i, j, d);
    S s(4); const S &r = {s}; S &q{s}; s.k = 9; const Z &z = {}; std::printf("%d %d %d\n", r.k, q.k, z.n);
    const int (&c)[3] = {1, 2, 3}; int (&&e)[2] = {4, 5}; std::printf("%d %d\n", c[2], e[1]);
    const std::initializer_list<int> &l = {1, 2, 3}; auto &&u = {1, 2}; std::printf("%d %d %d\n", (int)l.size(), (int)u.size(), (int)std::initializer_list<S>{1, 2, 3}.size());
    std::printf("%d %d %d %d %d %d\n", gr.k, gk.n, gl.n, g().k, f({5}), h({7, 8})); return 0;
}
