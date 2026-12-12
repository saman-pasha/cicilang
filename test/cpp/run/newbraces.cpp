// A BRACED NEW OF A PLAIN RECORD AND OF AN ARRAY (1.6.132; [expr.new]/9 and /24, [dcl.init.aggr]): one braced list for a union
// whose first member is a struct, for a struct whose first member is an array or a struct, `new V{ { 6, 7 } }'; an array of
// structs and of unions whose elements have their own lists, `new P[2]{ { 16, 17 }, { 18, 19 } }'; an array of arrays, `new
// int[n][2]', with no items, with `()', with a list an element and with the braces elided. The first two were `not lowered yet:
// expr(init(...))', and the second `[' of the third ended the read of its item
#include <cstdio>
struct P { int x, y; };
struct Q { P p; int k; };
union V { struct In { int a, b; } in; long l; };
struct A { int arr[3]; int n; };
struct B { A a; };
int main() {
    int n = 3;
    V *v = new V{ { 6, 7 } };
    B *b = new B{ { { 1, 2, 3 }, 4 } };
    A *a = new A{ { 9, 10, 11 } };
    Q *q = new Q{ { 3, 4 } };
    std::printf("%d %d %d %d\n", v->in.a + v->in.b, b->a.arr[2] + b->a.n, a->arr[2] + a->n, q->p.y + q->k);
    P *ps = new P[2]{ { 16, 17 }, { 18, 19 } };
    P *pz = new P[3]{ { 16, 17 } };
    Q *qs = new Q[2]{ { { 1, 2 }, 3 }, { { 4, 5 }, 6 } };
    V *vs = new V[2]{ { { 1, 2 } }, { { 3, 4 } } };
    P *pn = new P[n]{ { 20, 21 }, { 22, 23 } };
    std::printf("%d %d %d %d %d %d\n", ps[1].y + ps[0].x, pz[0].y, pz[2].x, qs[1].p.y + qs[1].k, vs[1].in.b, pn[1].y + pn[2].x);
    int (*m)[2] = new int[n][2];
    m[2][1] = 5;
    int (*z)[2] = new int[2][2]();
    int (*g)[2] = new int[2][2]{ { 20, 21 }, { 22, 23 } };
    int (*c)[2][2] = new int[n][2][2]{ { { 1, 2 }, { 3, 4 } } };
    P (*pp)[2] = new P[2][2]{ { { 1, 2 }, { 3, 4 } }, { { 5, 6 }, { 7, 8 } } };
    std::printf("%d %d %d %d %d %d %d\n", m[2][1], z[1][1], g[1][0], c[0][1][1], c[2][1][1], pp[1][1].y, (int)sizeof(*c));
    int (*e)[2] = new int[n][2]{ 1, 2, 3, 4, 5 };
    int (*f)[2][2] = new int[2][2][2]{ { 1, 2, 3 }, { { 4 }, 5, 6 } };
    double *d = new double[4]{ 1.5, 2.5 };
    char *s = new char[4]{ 'a', 'b' };
    std::printf("%d %d %d %d %d\n", e[0][1], e[1][1], e[2][0], e[2][1], f[0][1][0]);
    std::printf("%d %d %d %d %.1f %.1f %s\n", f[0][1][1], f[1][0][0], f[1][0][1], f[1][1][1], d[1], d[3], s);
    delete v; delete b; delete a; delete q;
    delete[] ps; delete[] pz; delete[] qs; delete[] vs; delete[] pn;
    delete[] m; delete[] z; delete[] g; delete[] c; delete[] pp;
    delete[] e; delete[] f; delete[] d; delete[] s;
    return 0;
}
