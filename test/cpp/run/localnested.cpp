// A LOCAL CLASS WHOSE MEMBER'S DECLARATION DEFINES A CLASS (1.6.131; [class.local], [class.nest]/1; 1.6.108's rule of a class's
// members, which walked a free function's `struct L { ... };' alone): one defined in its objects' declaration, `struct In {
// struct Deep { int d; } deep; } in, in2;', and one in a member function's body, a constructor's, a destructor's, a static
// member's, a member template's, a member defined out of its class, a function template's and a lambda's. `in.deep' was
// `no member named 'deep' in 'In'', where clang++ builds it
#include <cstdio>
struct A {
    int f() { struct In { int k = 4; struct Deep { int d = 2; } deep, deep2; } in, in2; return in.k + in2.k + in.deep.d + in2.deep2.d; }
    A() { struct C { struct Q { int v = 5; } q; } c; n = c.q.v; }
    ~A() { struct D { struct Q { int v = 6; } q; } d; n += d.q.v; }
    int n;
    static int s() { struct L { struct M { int m = 9; } a, b; } l; return l.a.m + l.b.m; }
    int g() const;
    template <class T> T t(T x) { struct TL { struct TM { int m = 1; } tm; } tl; return x + tl.tm.m; }
};
int A::g() const { struct O { struct P { int p = 8; } p1, p2; } o; return o.p1.p + o.p2.p + n; }
static int f() { struct In { int k = 4; struct Deep { int d = 2; } deep, deep2; } in, in2; return in.k + in2.k + in.deep.d + in2.deep2.d; }
static int g() { struct In { int k = 4; struct Deep { int d = 2; } deep, deep2; }; In in, in2; return in.k + in2.k + in.deep.d + in2.deep2.d; }
template <class T> static T t(T x) { struct TL { struct TM { int m = 1; } tm; } tl; return x + tl.tm.m; }
int main() {
    A a;
    auto lam = [] { struct LL { struct LM { int z = 3; } x, y; } ll; return ll.x.z + ll.y.z; };
    std::printf("%d %d %d %d %d %d\n", a.f(), a.n, A::s(), a.g(), a.t(10), lam());
    std::printf("%d %d %d\n", f(), g(), t(10));
    return 0;
}
