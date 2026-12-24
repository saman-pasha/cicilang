#include <cstdio>
struct T { int v; T(int x) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } ~T() { std::printf("-%d ", v); } };
int main() { const T &a{T(6)}; std::printf("| %d ", a.v); const T &b(T(7)); std::printf("| %d ", b.v); T &&c{T(8)}; std::printf("| %d\n", c.v); return 0; }
