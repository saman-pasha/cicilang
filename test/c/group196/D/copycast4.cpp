extern "C" int printf(const char *, ...);
struct Pl { int a; int b; }; struct B1 : Pl { int c; }; union U { int i; float f; }; struct Mt { int a; int m() { return a; } }; Pl mk(int a) { return Pl{a, a + 1}; }
int f(Pl p) { return p.a * 10 + p.b; }
int main() { Pl p{8, 9}; const Pl c{1, 2}; U u{5}; Pl &r = p; printf("%d %d %d %d\n", ((Pl)p).b, static_cast<Pl>(p).a, Pl(p).a, ((U)u).i); printf("%d %d %d\n", ((Pl)c).a, ((const Pl)p).b, ((Pl)mk(3)).b); printf("%d %d %d\n", f((Pl)p), f(static_cast<Pl>(r)), f(Pl(mk(4)))); Pl q = (Pl)p, s = static_cast<const Pl &>(p), t((Pl)c); q.a = 100; printf("%d %d %d %d\n", p.a, q.a, s.b, t.b); Mt m{4}; printf("%d\n", ((Mt)m).m()); B1 b{{6, 7}, 8}; printf("%d %d\n", ((Pl)b).b, static_cast<Pl &>(b).a); }
