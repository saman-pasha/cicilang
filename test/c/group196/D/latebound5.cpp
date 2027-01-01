#include <cstdio>
constexpr int f(int a) { return a + 1; }
template <int N> struct T { static constexpr int k = f(N); int a[k]; int b[f(k)]; };
struct W { T<2> t; char c; };
struct Z : T<3> { int d; };
T<1> g; struct V { T<4> v[f(1)]; T<5> *p; };
template <class X> struct U { X x[f(1)]; T<sizeof(X)> y; };
struct A { U<char> u; }; template <class X> struct D : U<X> { X z[f(2)]; };
struct E { D<short> d; }; int arr[sizeof(E)];
int main() { W w; w.c = 1; w.t.a[2] = 2; w.t.b[3] = 3; Z z; z.d = 4; z.b[4] = 5; V v; v.v[1].b[5] = 6; E e; e.d.z[2] = 7;
  printf("%d %d %d %d %d %d %d\n", (int) sizeof(W), (int) sizeof(Z), (int) sizeof g, (int) sizeof(V), (int) sizeof(A), (int) sizeof(E), (int) sizeof arr);
  printf("%d %d %d %d %d %d %d\n", w.c, w.t.a[2], w.t.b[3], z.d, z.b[4], v.v[1].b[5], e.d.z[2]); }
