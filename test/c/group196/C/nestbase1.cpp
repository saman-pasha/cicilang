// 1.6.214: a nested class over a plain struct that no other class has for a base, whatever holds the nested one
struct B { long k; }; struct B1 { long k; }; struct B2 { long k; }; struct B3 { long k; }; struct B4 { long k; }; struct B5 { long k; }; struct B6 { long k; }; struct B7 { long k; }; struct E { };
struct P { int k; struct N : B { int f() { return sizeof(k); } }; }; int a() { return P::N().f() - 8; }
struct P1 { int k; struct N : B1 { struct M : E { int j; } m; } n; }; int b() { P1 p{}; p.n.k = 3; p.n.m.j = 4; return p.n.k + p.n.m.j - 7; }
union U { int k; struct N : B2 { int j; } n; }; int c() { U u; u.n.k = 3; u.n.j = 4; return u.n.k + u.n.j - 7; }
struct D : B3 { int j; } d; int e() { d.k = 3; d.j = 4; return d.k + d.j - 7; }
struct P4 { int k; struct N : private B4 { long g() { k = 2; return k; } }; class C : public B4, E { public: int i; }; }; int f() { P4::N n; P4::C c; c.k = 4; c.i = 5; return n.g() + c.k + c.i - 11; }
struct P5 { struct : B5 { int j; } a; struct { struct Q : B5 { int w; } q; } b; }; int g() { P5 p; p.a.k = 1; p.a.j = 2; p.b.q.k = 3; p.b.q.w = 4; return p.a.k + p.a.j + p.b.q.k + p.b.q.w - 10; }
int h() { struct P { int k; struct N : B6 { int j; }; }; P::N n; n.k = 3; n.j = 1; return n.k + n.j - 4; }
struct P7 { int k; struct N : B7 { virtual int f() { return 1; } }; struct M : virtual B7 { int z; }; }; struct Q { P7::N n; P7::M m; }; int i() { Q q; q.n.k = 3; q.m.k = 4; B7 *b = &q.m; return q.n.f() + q.n.k + b->k - 8; }
int main() { return a() || b() || c() || e() || f() || g() || h() || i(); }
