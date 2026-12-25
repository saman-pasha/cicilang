extern "C" int printf(const char *, ...);
struct In { int w; In(int x = 1) : w(x * 100) {} virtual int id() { return 1; } };
struct G { struct In { int w; In(int x = 2) : w(x) {} virtual int id() { return 2; } }; struct L : In { }; struct M : ::In { }; struct N : virtual In { int id() override { return 3; } }; struct O { struct P : In { }; In q; }; class Q : public L { public: Q() : L() {} int z() { return In::id() + In::w; } }; };
struct H : G { struct R : In { }; }; template <class T> struct J { struct In { T w = 5; int id() { return 6; } }; struct S : In { }; struct U : ::In { }; };
int main() { G::L l; G::M m; G::N n; G::O::P p; G::Q q; H::R r; J<int>::S s; J<char>::U u; printf("%d %d %d %d %d %d %d %d\n", l.w, m.w, n.w, p.w, q.z(), r.w, s.w, u.w); printf("%d %d %d %d %d %d %d\n", l.id(), m.id(), n.id(), p.id(), r.id(), s.id(), u.id()); }
