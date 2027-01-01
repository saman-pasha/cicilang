extern "C" int printf(const char *, ...);
struct M { int id; M(int i) : id(i) {} M(const M &o) : id(o.id + 100) {} ~M() { printf("~%d ", id); } }; struct Agg { M m; int k = 4; }; struct Ag2 { M m; int k; }; struct Ag3 { Ag2 a; M n[2]; }; struct Hd { Ag2 a; int z; Hd(const Ag2 &x) : a(x), z(1) {} };
int val(Ag2 x) { return x.m.id; } Ag2 give(const Ag2 &x) { return x; }
int main() { Ag2 a{M(6), 1}; Ag2 b = a; Agg g{M(7)}; Agg h = g; Agg i(h); Ag3 z{{1, 2}, {3, 4}}; Ag3 y = z; Ag2 *p = new Ag2(a); Hd q(a); Hd r = q; Ag2 ar[2] = {a, b}; printf("%d %d %d %d %d %d\n", b.m.id, h.m.id, h.k, i.m.id, y.a.m.id, y.n[1].id); printf("%d %d %d %d %d %d %d\n", p->m.id, q.a.m.id, r.a.m.id, ar[0].m.id, ar[1].m.id, val(a), give(a).m.id); auto l = [a] { return a.m.id; }; printf("%d\n", l()); delete p; }
