extern "C" int printf(const char *, ...);
struct Mt { int a; int inc() { return ++a; } int get() const { return a; } }; struct Pl { int a; };
void bump(Pl &&p) { p.a++; } void bump2(Mt &&p) { p.a++; } int rd(const Pl &p, Pl &q) { q.a = 50; return p.a; }
int main() { Mt m{1}; Pl p{1}; printf("%d ", Mt(m).inc()); printf("%d\n", m.a); bump(Pl(p)); bump2(Mt(m)); printf("%d %d\n", p.a, m.a); printf("%d\n", rd(Pl(p), p)); p.a = 1; const Pl &r = Pl(p); p.a = 9; printf("%d %d\n", r.a, p.a); Mt &&q = Mt(m); q.a = 77; printf("%d\n", m.a); bump(static_cast<Pl>(p)); bump((Pl)p); printf("%d\n", p.a); }
struct Dv : Mt { int z; }; struct Dq : Pl { int z; }; typedef Pl Tp; int k1() { Dv d{{5}, 6}; int r = ((Mt)d).inc() * 10; r += static_cast<Mt>(d).inc() + Mt(d).inc(); return r * 10 + d.a; } int k2() { Dq d{{5}, 6}; bump((Pl)d); bump(Pl(d)); return ((Pl)d).a + Tp(d).a * 10 + Tp((Pl)d).a * 100; }
struct Ctr { ~Ctr() {} int v = 1; int up() { return ++v; } }; int k3() { Ctr c; int a = Ctr(c).up(); return a * 10 + c.v; } int k4 = printf("%d %d %d\n", k1(), k2(), k3());
