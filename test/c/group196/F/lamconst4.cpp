#include <cstdio>
template <int N> struct A { int a[N]; };
int main() { const int c = 5; auto l = [c] { static_assert(c == 5); return c; }; std::printf("%d %d\n", l(), (int)sizeof l); return 0; }
