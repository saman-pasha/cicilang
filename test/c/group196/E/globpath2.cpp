extern "C" int printf(const char *, ...);
struct In { int w; In(int x) : w(x * 100) {} int id() const { return 1; } };
struct G { struct In { int w; In(int x) : w(x) {} int id() const { return 2; } }; ::In k; In m; G() : k(3), m(4) {} int f() { ::In q(5); In r(6); ::In *p = &q; const ::In &c = k; return q.id() * 1000 + r.id() * 100 + p->w + c.id(); } ::In g(::In a) { a.w++; return a; } static ::In s; };
::In G::s(9);
int main() { G g; printf("%d %d %d %d %d %d\n", g.k.w, g.m.w, g.k.id(), g.f(), g.g(In(2)).w, G::s.w); }
