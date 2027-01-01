#include <cstdio>
template <int N> struct A { int a[N]; };
int main() { const int c = 5; auto l = [c] { A<c> a; return (int)sizeof a + c; }; std::printf("%d %d\n", l(), (int)sizeof l); return 0; }
