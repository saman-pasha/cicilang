#include <cstdio>
#include <string>
struct K { std::string s; int z; }; struct W { int v; W(int x) : v(x) {} W(const W &o) : v(o.v + 10) {} ~W() {} }; struct H { W w; int z; };
int f(K k) { return (int)k.s.size(); } K g(const K &k) { return k; } int fh(H h) { return h.w.v; } H gh(const H &h) { return h; }
int main() { K k{"abc", 1}; K k2 = k; std::printf("%d %zu %zu\n", f(k), g(k).s.size(), k2.s.size()); H h{W(1), 2}; H h2 = h; H h3(h); std::printf("%d %d %d %d\n", h2.w.v, h3.w.v, fh(h), gh(h).w.v); return 0; }
