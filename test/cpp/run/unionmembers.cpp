// A NAMED CLASS THAT A UNION CLASS'S MEMBER DECLARATION DEFINES IS A MEMBER TYPE OF THE UNION (1.6.131; [class.nest]/1; 1.6.108's
// rule of a class's members, which left a union's as they were): of a union with a method, nested in a class, with a
// constructor, over an array's and a pointer's declarator, and a class with a method of its own. `U::In x;' was `not lowered
// yet: no_member_type('U','In')', where clang++ builds it; the unions' sizes are their widest member's. A union of data members
// alone stays C's union, its braces, copies and `new' the plain union's
#include <cstdio>
union U { struct In { int a, b; } in; long l; int f() const { return in.a + in.b; } };
union V { struct In { int a, b; } in; long l; };
static V gv = { { 5, 6 } };
struct K { union Tag { struct Leaf { char c; } leaf; int i; int h() { return i; } } t; };
union A { struct { short lo, hi; } parts; int all; int sum() const { return parts.lo + parts.hi; } };
union B { struct P { int x; } p[2], *q; long l; B() : l(0) {} };
union C { struct Q { int v; int twice() const { return 2 * v; } } q; int raw; C(int n) { q.v = n; } };
int main() {
    U::In x = { 3, 4 };
    U u;
    u.in = x;
    V y = gv;
    V *pv = new V;
    pv->in.a = 1;
    y.in.b += pv->in.a - 1;
    delete pv;
    K::Tag::Leaf z = { 'q' };
    std::printf("%d %d %d %d %c\n", u.f(), (int)sizeof(U::In), (int)sizeof(U), y.in.b, z.c);
    A a;
    a.all = 0x00020001;
    B b;
    B::P bp = { 9 };
    b.p[1] = bp;
    C c(21);
    C::Q cq = c.q;
    std::printf("%d %d %d %d %d\n", a.sum(), b.p[1].x, c.q.twice(), cq.twice(), (int)sizeof(B));
    return 0;
}
