#include <cstdio>
namespace n { struct w { int k; }; struct s { int v; w x; }; namespace m { struct t { int a, b; }; } typedef s ss; using sa = s; }
using namespace n::m; using n::w; namespace q = n::m; using tt = n::m::t; typedef n::s gs;
template <class T> T mk() { return T{1, 2}; }
int main() { auto a = n::s{3, {4}}; auto b = n::m::t{1, 2}; auto c = t{3, 4}; auto d = q::t{5, 6}; auto e = tt{7, 8}; auto f = gs{9, {1}}; auto g = n::ss{1, {2}}; auto h = n::sa{3, {4}}; auto i = mk<n::m::t>(); struct lo { int a, b; }; auto j = lo{4, 5}; n::m::t *k = new n::m::t{6, 7}; auto l = ::n::m::t{8, 9};
  printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", a.x.k, b.b, c.b, d.b, e.b, f.x.k, g.x.k, h.x.k, i.b, j.b, k->b, l.b); delete k; return 0; }
