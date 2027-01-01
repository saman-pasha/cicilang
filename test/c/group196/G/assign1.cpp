#include <cstdio>
struct M { int a; M(int k = 0) : a(k) {} M(const M &) = default; M &operator=(const M &o) { a = o.a + 1; return *this; } }; struct P { M arr[2]; int k; }; struct Q { M g[2][2]; };
int main() { P p, q; q.arr[0].a = 3; q.arr[1].a = 5; q.k = 9; p = q; std::printf("%d %d %d\n", p.arr[0].a, p.arr[1].a, p.k); p = static_cast<P &&>(q); std::printf("%d\n", p.arr[1].a); Q x, y; y.g[1][1].a = 7; x = y; std::printf("%d\n", x.g[1][1].a); }
