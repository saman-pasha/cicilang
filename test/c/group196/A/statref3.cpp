#include <cstdio>
int two() { return 2; }
struct P { int x; ~P() { printf("~P%d\n", x); } };
P mk(int k) { return P{k}; }
template <class T> struct U { static inline T &&v = T(9); static inline const T &w = v; static constexpr auto &z = "tmpl"; T &&d; };
struct S { static inline int &&v = two(); static inline const P &p = mk(4); static inline P &&q = mk(5); static P &&o; };
P &&S::o = mk(6);
int main() { S::v++; int k = 3; U<int> u{(int &&)k}; u.d = 11; printf("%d %d %d %d %d %d %zu %d\n", S::v, S::p.x, S::q.x, S::o.x, U<int>::v, U<long>::w == 9, sizeof U<int>::z, k); }
