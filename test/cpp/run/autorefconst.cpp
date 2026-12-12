#include <stdio.h>
struct P { int a; int b; };
struct Q { P p; int arr[2]; mutable int m; };
typedef const P CP;
int gi = 40;
P gp = {1, 2};
P &getref() { return gp; }
const P &getcref() { return gp; }
struct A { int x; int &r = x; const int &c = 5; int &&rr = 6; int &g = gi; };
struct B { int &r; const int &c; };
struct M {
    static int s;
    int v = 3;
    int f(int &r = gi) { return r; }
    int g(const int &r = 5) { return r; }
    int h(int &&r = 7) { return r; }
    static int k(int &r = s) { return r; }
    int get() const { auto &x = v; return x; }
    int get2() const { auto &x = this->v; auto &[p, q] = pr; return x + p + q; }
    P pr = {10, 20};
};
int M::s = 9;
int main() {
    const P cp{3, 4};
    const Q cq{{5, 6}, {7, 8}, 1};
    const P *pp = &cp;
    const int ci = 9;
    const int carr[2] = {1, 2};
    int arr[2] = {11, 12};
    P np{1, 2};
    auto &c = cp.a; auto &d = cq.p.b; auto &e = cq.arr[1]; auto &f = pp->b; auto &g = *pp; auto &h = ci; auto &&i = ci; auto &&j = cp.a;
    auto &k = cq.m; k = 2;
    auto &l = carr; auto &m = carr[1]; auto &n = cq.p; auto &o = arr; o[0] = 13;
    printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", c, d, e, f, g.a, h, i, j, cq.m, l[0], m, n.a, arr[0]);
    auto &[x, y] = cp; auto &&[x2, y2] = cp; auto &[x3, y3] = carr; const auto &[x4, y4] = np; auto &[x5, y5] = cq.p; auto &[x6, y6] = np; x6 = 5;
    auto &[x7, y7] = getref(); x7 = 8; auto &[x8, y8] = getcref(); auto &[x9, y9] = *pp; auto &&[xa, ya] = getref(); auto &&[xb, yb] = P{21, 22}; const auto &[xc, yc] = P{23, 24};
    printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", x + y, x2 + y2, x3 + y3, x4 + y4, x5 + y5, np.a, gp.a, x8, y9, xa, xb + yb, xc + yc, x7, y8);
    A a{1}; a.r = 30;
    int z = 2; B b{z, z}; b.r = 31;
    M mo; int w = 4;
    printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", a.x, a.c, a.rr, a.g, z, b.c, mo.f(), mo.f(w), mo.g(), mo.h(), M::k(), mo.get(), mo.get2());
    CP tp{14, 15};
    auto &t = tp.a; auto &[t1, t2] = tp; auto &tq = tp;
    int arr3[3] = {11, 12, 13};
    P ps[2] = {{1, 2}, {3, 4}};
    auto &o3 = arr3; int (&q3)[3] = arr3; auto &pr = ps;
    for (auto &x : o3) x++;
    for (int x : q3) printf("%d ", x);
    for (const auto &x : l) printf("%d ", x);
    for (auto &[a1, b1] : pr) { a1 += 10; printf("%d %d ", a1, b1); }
    for (auto &p : pr) printf("%d ", p.a);
    printf("%d %d %d %zu\n", t, t1 + t2, o3[2], sizeof(o3));
    int v9 = 1; int *const cp9 = &v9; auto &rp = cp9; *rp = 2;
    const int &cr = ci; auto &r2 = cr; auto &pc = (cp.a); auto &ar = cq.arr;
    printf("%d %d %d %d %d\n", v9, r2, pc, ar[1], tq.b);
    return 0;
}
