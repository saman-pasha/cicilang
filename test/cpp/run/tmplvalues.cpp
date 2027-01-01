// Values in templates' bodies (1.6.71): a value parameter, a class template's members and a static constexpr member, beside
// later globals of the parameters' names
#include <cstdio>
template <int N> int nval() { return N; }
template <class T, int M> struct A { int a[M]; static constexpr int k = M; int get() const { return M + k + w; } int w = 1; };
template <class T> struct B { T v; int f() const { return (int)v + g; } static constexpr int g = 2; };
int N = 30;
int M = 40;
int main() { A<int, 3> a{}; B<long> b{5}; std::printf("%d %d %d %d %d\n", nval<4>(), a.get(), b.f(), N, M); return 0; }
