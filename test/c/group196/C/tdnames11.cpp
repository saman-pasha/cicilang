// 1.6.214: a typedef of a tag whose array's bound is a function's call, its size 0 with no word
#include <cstdio>
constexpr int f(int a) { return a + 1; }
typedef struct T1 { int a[f(2)]; } T1;
struct { int a[f(3)]; } g1;
struct X { struct { int a[f(1)]; } u; union { int b[f(2)]; char c; }; union { int d[f(4)]; }; };
typedef union T2 { char a[f(6)]; } T2;
struct Y { union Z { char a[f(8)]; } z; struct W { char b[f(9)]; int g() { return b[0]; } } w; };
struct V { int a[f(1)]; V() { a[0] = 1; a[1] = 2; } V(const V &) = default; int s() { int t = 0; for (int x : a) t += x; return t; } };
struct VV { V v[f(1)]; };
constexpr int tab[f(1)] = { 4, 5 }; struct Tb { char a[tab[1]]; };
int main() { VV w; V v2 = w.v[1]; struct Lo { int a[f(5)]; } lo; lo.a[5] = 3; Y y; y.w.b[9] = 4; y.w.b[0] = 8; g1.a[3] = 5; X x; x.b[2] = 7; x.u.a[1] = 6; x.d[4] = 9;
  printf("%d %d %d %d %d %d\n", (int) sizeof(T1), (int) sizeof g1, (int) sizeof(X), (int) sizeof(T2), (int) sizeof(Y), (int) sizeof(VV));
  printf("%d %d %d %d %d %d %d %d %d\n", (int) sizeof(Lo), v2.s(), w.v[0].s(), y.w.g(), g1.a[3], x.b[2], x.u.a[1], x.d[4], (int) sizeof(Tb)); }
