#include <cstdio>
template <int N> struct A { int a[N]; };
int main() { const int c = 5; auto l = [&] { const int &r = c; enum { Q = c }; int a[c + 1]; return (int)sizeof a + Q + r; }; std::printf("%d %d\n", l(), (int)sizeof l); return 0; }
