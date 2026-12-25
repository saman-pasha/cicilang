#include <cstdio>
struct Len { int v; constexpr explicit Len(int x) : v(x) {} constexpr int count() const { return v; } };
template <class R> struct Du { R r; Du() = default; constexpr explicit Du(R x) : r(x) {} template <class Q> constexpr Du(const Du<Q> &o) : r(o.count()) {} constexpr R count() const { return r; } };
using sec = Du<int>; using lsec = Du<long>;
template <class D> requires(Len(D{1}).count() == 1) int f1(D) { return 1; }
int f1(...) { return 0; }
template <class D> requires(sec(D{1}).count() == 1) int f2(D) { return 1; }
int f2(...) { return 0; }
constexpr int k1 = Len(Len{1}).count();
constexpr int k2 = sec(sec{1}).count();
constexpr int k3 = lsec(sec{1}).count();
int main() { std::printf("%d %d %d %d %d %d\n", f1(Len{5}), f2(sec{5}), f2(lsec{1}), k1, k2, k3); }
