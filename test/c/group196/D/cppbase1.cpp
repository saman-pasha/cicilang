// a base's constant in a class's bounds and widths, a global of its name hidden (1.6.196; [class.member.lookup]): the array had no element, with no word
#include <cstdio>
struct H { static const int n = 5; static constexpr int m = 6; enum { q = 7 }; };
struct G { static const int gn = 3; };
struct A1 : H { int b[n]; };
struct A2 : H { int b[n]; int c; };
struct A3 : H { int b[n + 1][2]; int c; };
struct A4 : H, G { int b : m; int c : q; unsigned d : gn; char e[gn]; };
int n = 9;
struct A5 : H { int b[n]; unsigned c : n; };
template <int N> struct K { static const int v = N; };
struct A6 : K<4> { unsigned c : v; int d[v]; };
template <class T> struct A7 : K<3> { T a[v]; int z; };
struct A8 : A2 { char t[n]; };
int main() {
  A2 a; a.c = 3; for (int i = 0; i < 5; i++) a.b[i] = i;
  A5 b; b.c = 21; A6 c; c.c = 9; c.d[3] = 4; A7<char> d; d.a[2] = 'x'; d.z = 8;
  printf("%zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof(A1), sizeof(A2), sizeof(A3), sizeof(A4), sizeof(A5), sizeof(A6), sizeof(A7<char>), sizeof(A8));
  printf("%d %d %d %d %d %c %d\n", a.c, a.b[4], b.c, c.c, c.d[3], d.a[2], d.z);
}
