#include <cstdio>
template <int N> struct A { int a[N]; };
int main() { const int c = 5; auto l = [c] { int a[c] = {1}; return a[0] + c; }; std::printf("%d %d\n", l(), (int)sizeof l); return 0; }
