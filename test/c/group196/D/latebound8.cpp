#include <cstdio>
constexpr int f(int a) { return a + 1; }
template <int N> struct T { int a[N]; static constexpr int n = N; };
struct A : T<f(2)> { int z; };
struct B { T<f(4)> t; static constexpr int k = T<f(5)>::n; char c[k]; };
template <int N = f(1)> struct D { char c[N]; };
struct F { D<> d; D<f(3)> e; };
struct G { static constexpr int k = f(2); T<k> t; T<k + 1> u; };
struct H { int f1(int (&a)[f(2)]) { return sizeof(a); } T<f(1)> g() { return T<f(1)>(); } };
int main() { int q[3]; printf("%d %d %d %d %d %d\n", (int) sizeof(A), (int) sizeof(B), (int) sizeof(F), (int) sizeof(G), H().f1(q), (int) sizeof(H().g())); }
