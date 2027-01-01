extern "C" int printf(const char *, ...);
struct Nd { int v; Nd *nx; }; struct Nc { const char *s; int v; }; struct Rc { int a, b; }; struct Nr { Rc r; Nr *n; }; struct Rf { const int &r; Rf *n; };
struct L { Nd st[4]; int n = 0; Nd *h = nullptr; void push(const int &v) { st[n] = Nd{v, h}; h = &st[n++]; } Nc c[4]; void pc(const int &v) { c[0] = Nc{"a", v}; c[1] = {"b", v}; } Nr q[2]; void pr(const Rc &r, Rc &&s) { q[0] = Nr{r, nullptr}; q[1] = {s, &q[0]}; } };
template <class T> struct V { T d[8]; int n = 0; struct E { T v; int i; } last{}; void add(const T &t) { d[n] = t; last = E{t, n++}; } };
int main() { L l; l.push(3); l.push(4); l.pc(5); l.pr({1, 2}, {3, 4}); printf("%d %d %d %d %d\n", l.h->v, l.h->nx->v, l.c[1].v, l.q[0].r.b, l.q[1].n->r.a); V<double> v; v.add(1.5); v.add(2.5); printf("%g %d\n", v.last.v, v.last.i); }
