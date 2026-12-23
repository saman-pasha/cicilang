// conversion functions and their const, & and && twins: each its own symbol, chosen by the object
#include <cstdio>
struct A { operator int() { return 5; } operator int() const { return 6; } };
struct P { int v; operator int *() { return &v; } operator const int *() const { return &v; } operator bool() { return true; } operator bool() const { return false; } };
struct Q { operator char() & { return 'l'; } operator char() const & { return 'c'; } operator char() && { return 'r'; } };
struct R { operator int() const { return 1; } operator int() { return 2; } explicit operator bool() const { return false; } explicit operator bool() { return true; } };
struct S : R { int ow() const { return *this; } int mine() { return *this; } bool b() const { return *this ? true : false; } };
struct B { int v; operator int &() { return v; } operator const int &() const { return v; } };
template <class T> struct W { T t; operator T() { return t; } operator T() const { return t + 1; } };
struct H { A a; const A c{}; int f() const { return a; } int g() { return (int)a * 10 + c; } };
static int take(int x) { return x; }
static int ref(const A &a) { return a; } static int mut(A &a) { return a; }
int main() {
    A a; const A c{}; std::printf("%d %d\n", (int)a, (int)c); int x = a, y = c; std::printf("%d %d\n", x, y);
    P p{1}; const P k{2}; bool t = p, f = k; Q q; const Q d{}; char l = q, m = d, z = Q{}; std::printf("%d %d %c%c%c\n", t, f, l, m, z);
    R r; const R s{}; std::printf("%d %d %d %d\n", (int)r, (int)s, r ? 1 : 0, s ? 1 : 0);
    S o; const S n{}; std::printf("%d %d %d %d %d\n", o.ow(), o.mine(), o.b(), (int)n, !n);
    B b{3}; const B e{4}; int &w = b; w = 5; int u = e, v = b; std::printf("%d %d %d\n", b.v, u, v);
    W<int> g{7}; const W<int> h{8}; std::printf("%d %d\n", (int)g, (int)h);
    H i; const H j{}; std::printf("%d %d %d\n", i.f(), i.g(), j.f());
    const A *pc = &a; A *pa = &a; std::printf("%d %d %d %d %d %d\n", take(a), take(c), ref(a), mut(a), (int)*pc, (int)*pa);
    int arr[8] = {0, 1, 2, 3, 4, 50, 60, 7}; std::printf("%d %d %d\n", arr[a], arr[c], a + c); switch (c) { case 6: std::puts("six"); break; default: std::puts("other"); }
    return 0;
}
