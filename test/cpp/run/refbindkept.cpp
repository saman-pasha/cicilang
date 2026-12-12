// WHAT THE RULES OF A REFERENCE'S BINDING KEEP (1.6.133; [dcl.init.ref]/5): a class's prvalue for an rvalue and for a const
// reference, a moved class object and a static cast of one for an rvalue and a const reference, a class's lvalue, a call
// that gives a reference, a derived object for its base's reference; a return of a global, a member, a reference
// parameter, a moved parameter, a conditional of two lvalues, `*this', a derived member for a base's reference and a
// lambda's reference result; member references bound to their constructor's parameters; default arguments of reference
// parameters, init-captures by reference of lvalues, and static casts to a reference that binds
#include <cstdio>
#include <utility>
struct S { int v; S(int v) : v(v) {} };
struct P { int a, b; };
struct D : S { D() : S(7) {} };
static S make() { return S(3); }
static S &same(S &s) { return s; }
static int g1 = 10, g2 = 20;
static S gs(30);
static D gd;
static int &rg() { return g1; }
static int &rp(int &x) { return x; }
static int &&rm(int &&x) { return std::move(x); }
static int &rc(bool b) { return b ? g1 : g2; }
static S &rs() { return gs; }
static S &rb() { return gd; }
static const int &rk() { return g2; }
static int &&rx() { return static_cast<int &&>(g1); }
struct Box {
    int n; S s;
    Box() : n(1), s(2) {}
    int &num() { return n; }
    S &obj() { return s; }
    Box &self() { return *this; }
    const S &cobj() const { return s; }
};
static int dflt(int &x = g1, const int &c = 7, int &&r = 8) { return x + c + r; }
struct Refs {
    int &r; const int &c; S &s; const P &p;
    Refs(int &x, const int &y, S &o, const P &q) : r(x), c(y), s(o), p(q) {}
};
int main() {
    S s(1); D d; P p = { 2, 3 }; int i = 4;
    S &&a = S(2);
    S &&b = make();
    S &&c = std::move(s);
    S &&e = static_cast<S &&>(s);
    S &&f = D();
    const S &g = S(4);
    const S &h = make();
    const S &cs = std::move(s);
    S &j = same(s);
    S &k = d;
    S &m = (s);
    S &n = *&s;
    auto &&o = s;
    auto &&q = make();
    int &&ri = std::move(i);
    P &&rp2 = std::move(p);
    ri += 1; rp2.a += 1; c.v += 10;
    std::printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", a.v, b.v, c.v, e.v, f.v, g.v, h.v, cs.v, j.v, k.v, m.v, n.v, o.v, q.v);
    std::printf("%d %d %d\n", i, p.a, s.v);
    Box bx;
    rg() += 1; rp(i) += 1; rc(false) += 1; rs().v += 1; rb().v += 1; bx.num() += 1; bx.obj().v += 1; bx.self().n += 1;
    int t = 5;
    auto lam = [&]() -> int & { return t; };
    lam() += 1;
    std::printf("%d %d %d %d %d %d %d %d %d %d %d\n", g1, g2, i, gs.v, gd.v, bx.n, bx.s.v, bx.cobj().v, rk(), rm(9), rx() + t);
    auto cap = [&cr = t, &cs2 = s] { cr += 1; return cr + cs2.v; };
    int &sc1 = static_cast<int &>(t);
    S &sc2 = static_cast<S &>(d);
    sc1 += 1;
    std::printf("%d %d %d %d\n", dflt(), cap(), t, sc2.v);
    Refs rf(i, g2, s, p);
    rf.r += 1; rf.s.v += 1;
    std::printf("%d %d %d %d %d\n", i, rf.c, s.v, rf.p.a, rf.p.b);
    return 0;
}
