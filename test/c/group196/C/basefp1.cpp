extern "C" int printf(const char *, ...);
int two(int x) { return 2 * x; } int six(int x, int y) { return x * y; }
struct N { int (*f)(int); }; struct M2 : N { int (*h)(int, int) = six; int go() { return f(1) + h(2, 3) + this->f(4) + N::f(5); } }; struct G : M2 { int z = 1; int all() { return f(1) + h(2, 2); } virtual ~G() { } };
struct V : virtual G { int w() { return f(7); } };
int main() { G g; g.f = two; G *p = &g; const G &c = g; printf("%d %d %d %d %d\n", g.f(3), p->f(4), c.h(5, 6), p->go(), g.all()); V v; v.f = two; printf("%d %d %d\n", v.f(3), v.w(), (&v)->h(2, 9)); printf("%d %d\n", p->M2::h(1, 2), g.N::f(8)); }
