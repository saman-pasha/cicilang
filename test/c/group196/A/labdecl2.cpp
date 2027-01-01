// a type's name declared after a label ([stmt.label]/1), the block's
#include <cstdio>
namespace n { struct S { int v; }; }
int f(int a) {
  int k = 0;
 L: typedef long T;
  T z = a;
  k += (int) (z + (int) sizeof(T));
  if (a > 2) { a--; goto L; }
  return k;
}
int g(int a) {
 L: using n::S;
  S s = { a };
  if (a > 4) { a--; goto L; }
  return s.v;
}
int h(int a) {
  switch (a) {
  case 1: case 3: using U = char; U b = 3; return b + (int) sizeof(U);
  default: typedef short V; V c = 2; return c + (int) sizeof(V);
  }
}
int main() { std::printf("%d %d %d %d %d\n", f(4), g(7), h(1), h(3), h(9)); }
