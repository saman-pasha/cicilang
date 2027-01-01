#include <cstdio>
#include <utility>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } T(T &&o) : v(o.v) { o.v = -1; std::printf("m%d ", v); } T &operator=(const T &o) { v = o.v; std::printf("=%d ", v); return *this; } T &operator=(T &&o) { v = o.v; o.v = -2; std::printf("M%d ", v); return *this; } ~T() { std::printf("-%d ", v); } };
namespace b7 {
struct U { int k; operator T() const { return T(k); } }; struct G { T t; }; int run() { T a[2] = {1, 2}; U u{7}; a[0] = u; a[1] = U{8}; G g{3}; g.t = 9; g.t = u; T *p = &a[1]; *p = 10; p->operator=(11); std::printf("|\n"); return 0; }
}
int main() { b7::run(); return 0; }
