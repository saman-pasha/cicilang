extern "C" int printf(const char *, ...);
struct A { int a; int b = 4; int s() const { return a + b; } }; struct B { int a; int b = a + 1; }; struct C { A x; int k = 6; };
int x = 3; A g{x}; static A h{x}; const A c{x}; B q{x}; A t[2] = { { x }, { x + 1 } }; C z{ { x } }; C z2{ { 1 } };
int main() { printf("%d %d %d %d %d %d %d %d %d\n", g.b, h.b, c.b, q.b, t[0].b, t[1].b, z.x.b, z.k, z2.x.b + z2.k); static A s{x}; static const A &r{x}; const A &l{x}; A m[2] = { { x } }; printf("%d %d %d %d %d\n", s.b, r.b, l.b, m[0].b, m[1].b); }
