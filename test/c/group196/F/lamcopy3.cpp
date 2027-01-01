#include <cstdio>
struct T { int v; T(int x) : v(x) {} T(const T &o) : v(o.v + 10) {} ~T() { std::printf("-%d ", v); } };
struct S { T t{9}; int q; auto g() { return [t = t, this] { return t.v + q; }; } auto h() { return [t = t] { return t.v; }; } }; int main() { S s; s.q = 1; { auto h = s.g(); std::printf("| %d\n", h()); } { auto h = s.h(); std::printf("| %d\n", h()); } std::printf("\n"); return 0; }
