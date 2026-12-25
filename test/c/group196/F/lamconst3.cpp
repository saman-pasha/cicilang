#include <cstdio>
template <int N> struct A { int a[N]; };
int main() { const int c = 5; auto l = [c] { switch (5) { case c: return 1; } return c; }; std::printf("%d %d\n", l(), (int)sizeof l); return 0; }
