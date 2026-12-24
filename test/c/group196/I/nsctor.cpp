// a namespace's class with constructors that holds an instance: each object made by its constructor, and a namespace's typedefs of instances (1.6.214)
#include <vector.pl>
extern "C" int printf(const char *, ...);
namespace n { struct C { vector<int> v; int k; C() { push(v, 1); k = 5; } C(int n) { for (int i = 0; i < n; i++) push(v, i); k = n; } int len_() const { return (int)len(v) * 10 + k; } }; C g; }
n::C h; static n::C sa[2];
int np7(); int gl1(); int main() { np7(); gl1(); n::C c, d(4); n::C e; n::C *p = new n::C; n::C a[2]; n::C *q = new n::C[2]; static n::C s; printf("%d %d %d %d %d %d %d %d %d %d\n", c.len_(), d.len_(), e.len_(), p->len_(), a[1].len_(), q[1].len_(), s.len_(), h.len_(), n::g.len_(), sa[1].len_()); delete p; delete[] q; return 0; }
namespace t { typedef vector<int> ints; using doubles = vector<double>; ints mk(int a) { ints v; push(v, a); return v; } }
int np7() { t::ints a = t::mk(3); t::doubles d = [double; 1.5]; push(a, 4); push(d, 2.5); for (int x : a) printf("%d\n", x); for (double x : t::mk(7)) printf("%g\n", x); printf("%g\n", d[1]); return 0; }
struct bag { vector<int> v; int k; bag() : k(3) {} }; struct plain { vector<int> v; int k; }; vector<int> gg;
int gl1() { ::bag b; push(b.v, 2); ::plain p; p.k = 1; push(p.v, 1); push(p.v, 1); push(::gg, 1); printf("%d %d %d %d %d\n", b.k, (int)len(b.v), p.k, (int)len(p.v), (int)len(::gg)); ::bag *q = new ::bag; push(q->v, 3); printf("%d\n", (int)len(q->v)); delete q; return 0; }
