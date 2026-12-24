// a scalar's and a class's direct initialization beside implicit functions: which function serves
extern "C" int printf(const char *, ...);
struct A { int k; operator int() const { return k; } explicit operator long() const { return k * 10; } explicit operator double() const { return k + .5; } };
struct B { int k; operator int() & { return 1; } operator int() const & { return 2; } explicit operator bool() const { return false; } };
template <class T> struct Box { T t; operator T &() { return t; } explicit operator T *() { return &t; } };
struct Vec { int x, y; }; struct Pt { int x, y; explicit operator Vec() const { return {x, y}; } operator int() const { return x + y; } };
struct H { long l; double d; Vec v; int i; H(const A &a, const Pt &p) : l(a), d(a), v(p), i(p) {} };
struct Holder { Vec v; Holder(Pt p) : v{Vec(p)} {} };
enum class Col { r, g }; struct Cc { explicit operator Col() const { return Col::g; } };
struct Cs { Col c; Cs(Cc x) : c(x) {} };
int take(long v) { return (int)v; }
int main() {
    A a{4}; long l(a), l2 = a; double d(a), d2 = a; int i(a); printf("%ld %ld %g %g %d %d\n", l, l2, d, d2, i, take(a));
    B b{0}; const B cb{0}; int j(b), k(cb); printf("%d %d %d %d\n", j, k, b ? 1 : 0, bool(b)); switch (b) { case 1: printf("one\n"); }
    Box<int> x{5}; int p(*static_cast<int *>(x)); int &r(x); r = 6; int y(x); printf("%d %d %d\n", p, r, y);
    H h(a, Pt{1, 2}); printf("%ld %g %d %d %d\n", h.l, h.d, h.v.x, h.v.y, h.i); Holder ho(Pt{3, 4}); printf("%d\n", ho.v.y);
    Cc c; Col q(c); printf("%d %d\n", (int)q, (int)Cs(c).c); long *np = new long(a); double *nd = new double(a); printf("%ld %g\n", *np, *nd); delete np; delete nd;
    int arr[(int)sizeof(A)]; arr[2] = 9; A two{2}; printf("%d\n", arr[two]); static long sl(a); static double sd{a}; printf("%ld %g\n", sl, sd); int *n = new int[a]; delete[] n;
}
