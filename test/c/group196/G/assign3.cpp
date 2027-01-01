#include <cstdio>
struct M { int a; M(int k = 0) : a(k) {} M(const M &o) : a(o.a + 10) {} M &operator=(const M &o) { a = o.a + 1; return *this; } M(M &&o) : a(o.a + 100) {} M &operator=(M &&o) { a = o.a + 1000; return *this; } ~M() {} };
struct P { M arr[2]; int k = 1; P() {} P &operator=(const P &) = default; P(const P &) = default; P(P &&) = default; P &operator=(P &&) = default; };
int main() { P p, q; q.arr[1].a = 5; p = q; std::printf("%d\n", p.arr[1].a); P r = q; std::printf("%d\n", r.arr[1].a); P s = static_cast<P &&>(q); std::printf("%d\n", s.arr[1].a); s = static_cast<P &&>(p); std::printf("%d\n", s.arr[1].a); }
