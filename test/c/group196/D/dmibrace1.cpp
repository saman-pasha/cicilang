// a record's default member initializer of one value in braces, a static data member's in its class
struct Dt { int v; ~Dt() { v = 0; } }; struct Pl { int a; int b; }; struct Nst { Pl q; int k; };
struct W { static Dt sm; static inline Dt si = {21}; static inline Dt s2{22}; }; Dt W::sm = {20};
struct W2 { static inline Pl p = {1, 2}; static inline const Pl q = {3}; static constexpr Pl r = {4, 5}; int k; };
struct R { Pl p = {1}; Pl u{2}; Nst n = {{3}}; Nst m = {4}; Dt d = {5}; const Pl c = {6}; Pl a[2] = {{7}}; };
int main() { R r; return W::si.v + W::s2.v + W::sm.v + W2::p.b + W2::q.a + W2::r.a + r.p.a + r.u.a + r.n.q.a + r.m.q.a + r.d.v + r.c.a + r.a[0].a + r.a[1].b - 100; }
