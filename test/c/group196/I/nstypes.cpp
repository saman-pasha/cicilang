// a namespace's types as the elements of the containers, named by their paths in it and out of it: one instance a type (1.6.214)
#include <vector.pl>
#include <map.pl>
#include <optional.pl>
#include <pair.pl>
extern "C" int printf(const char *, ...);
namespace n { struct P { int x, y; }; struct H { vector<int> v; int k; }; enum E { A, B }; }
int sc1() { vector<n::P> a; n::P p = { 1, 2 }; push(a, p); vector<n::P *> b; push(b, &p); map<int, n::P> m; m[1] = p; vector<n::H *> c; n::H h; h.k = 4; push(c, &h); vector<n::E> e; push(e, n::B); printf("%d %d %d %d %d\n", a[0].y, b[0]->x, m[1].y, c[0]->k, (int)e[0]); return 0; }
namespace a { struct P { int z; }; vector<P> mk(int k) { vector<P> v; P p = { k }; push(v, p); return v; } } namespace b { struct P { double w; }; vector<P> mk(double k) { vector<P> v; P p = { k }; push(v, p); return v; } }
int main() { sc1(); n::P p = { 1, 2 }; optional<n::P> o = p; pair<int, n::P> q = { 3, p }; printf("%d %d %d\n", has_value(o), q.first, q.second.y);
  vector<a::P> x = a::mk(7); vector<b::P> y = b::mk(2.5); printf("%d %g\n", x[0].z, y[0].w); return 0; }
