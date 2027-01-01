#include <cstdio>
#include <utility>
struct V { int v; bool operator==(const V &o) const { return v == o.v; } bool operator<(const V &o) const { return v < o.v; } }; enum class E { a, b }; namespace n { struct W { int k; friend bool operator<(const W &a, const W &b) { return a.k < b.k; } }; }
int f1(V a, V b) { using namespace std::rel_ops; return (a != b) * 1000 + (a > b) * 100 + (a <= b) * 10 + (a >= b); }
int f2(n::W a, n::W b) { using std::rel_ops::operator>; return a > b; }
struct X { int k; bool operator>(const X &o) const { return k > o.k + 5; } bool operator<(const X &o) const { return k < o.k; } };
using namespace std::rel_ops; int f3(X a, X b) { return (a > b) * 10 + (a >= b); } template <class T> int ge(T a, T b) { return a >= b; }
int main() { std::printf("%d %d %d %d %d\n", f1(V{1}, V{2}), f1(V{2}, V{2}), f2(n::W{3}, n::W{2}), f3(X{3}, X{1}), f3(X{9}, X{1})); std::printf("%d %d %d\n", ge(V{1}, V{2}), ge(E::b, E::a), E::a >= E::b); return 0; }
