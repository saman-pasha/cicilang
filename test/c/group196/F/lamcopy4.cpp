#include <cstdio>
struct C { int n; C(int x) : n(x) {} C(const C &o) : n(o.n + 10) {} };
template<class G> int ap(G g) { return g(); }
int main() { C c(1); auto l = [c] { return c.n; }; auto f = [](auto g) { return g(); }; std::printf("%d\n", f(l)); std::printf("%d\n", ap(l)); auto h = [](decltype(l) g) { return g(); }; std::printf("%d\n", h(l)); struct K { C c; }; auto z = [](K k) { return k.c.n; }; K k{c}; std::printf("%d\n", z(k)); return 0; }
