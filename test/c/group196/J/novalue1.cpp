struct S { int f(); int g(int); static int h(); static int hh(int); int a; int k(); int k(int); int d(int = 1); template<class T> int t(T); };
int f1(S s, S *p) {
    s.f;
    p->f;
    s.k;
    int x = s.f;
    int y = p->g;
    if (s.f) return 1;
    s.d;
    s.t;
    int (*q)() = s.h; int (*r)(int) = p->hh; auto t = s.h;
    return s.k;
}
struct M {
    int f(); int g(int); int a;
    typedef int T; struct N { }; enum E { e };
    int m() {
        f;
        int x = g;
        if (f) return 1;
        this->f;
        return f;
    }
    int m1() { return T; }
    int m2() { return N; }
    int m3() { return E; }
};
struct B { int f(); };
struct D : B { int g() { return f; } };
int f2(D s) { return s.f; }
struct R { int a; };
typedef int T;
enum E { e };
using U = R;
template<class X> struct W { X a; };
namespace n { int x; }
int f3() { return R; }
int f4() { int x = R; return R + 1; }
int f5() { return E; }
int f6() { return T; }
int f7() { return U; }
int f8() { return W; }
int f9() { return n; }
int g1(int);
int f10() { return g1(R) + zz2; }
int f11() {
    R.a;
    R->a;
    R + 1;
    T + 1;
    E + 1;
    U.a;
    T = 5;
    R.a = 1;
    R.f(1);
    W.a;
    W + 1;
    n + 1;
    n.x;
    return zz3;
}
