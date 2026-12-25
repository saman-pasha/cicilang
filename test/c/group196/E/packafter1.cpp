#include <cstdio>
template <class... Ts, bool B = false> int f() { return sizeof...(Ts) * 10 + B; }
template <class... Ts, int N = 4> int g(Ts... ts) { return sizeof...(Ts) * 10 + N; }
struct S { template <class... Ts, bool B = true> static int m() { return sizeof...(Ts) * 10 + B; } };
int main() { std::printf("%d %d %d %d\n", f<int, char, long>(), f<>(), g<int, long>(1, 2), S::m<int, S>()); return 0; }
