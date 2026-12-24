#include <stdio.h>
int made, gone, copied;
struct K { int v; K(int x) : v(x) { ++made; } K(const K &o) : v(o.v) { ++copied; } ~K() { ++gone; } };
struct Kc { int v; operator K() const { return K(v); } };
struct P { int a; }; struct D : P { int b; };
int main() {
  K ks[2] = {K(1), K(2)}; int arr[3] = {1, 2, 3}; int s = 0; Kc cs[2] = {{4}, {5}}; D ds[2] = {}; ds[0].a = 7;
  for (K k : ks) s += k.v; printf("%d %d %d %d\n", s, made, gone, copied);
  for (K k : arr) { if (k.v == 2) continue; s += k.v; } printf("%d %d %d %d\n", s, made, gone, copied);
  for (const K &k : arr) s += k.v; printf("%d %d %d %d\n", s, made, gone, copied);
  for (K k : cs) s += k.v; printf("%d %d %d %d\n", s, made, gone, copied);
  for (K &&k : cs) s += k.v; printf("%d %d %d %d\n", s, made, gone, copied);
  for (P p : ds) s += p.a; for (const K &k : ks) s += k.v; for (long l : arr) s += l; for (double d : arr) s += d * 2; printf("%d %d %d %d\n", s, made, gone, copied);
  for (auto k : ks) s += k.v; for (auto &k : ks) s += k.v; for (const auto k : ks) s += k.v; printf("%d %d %d %d\n", s, made, gone, copied);
  int m[2][2] = {{1, 2}, {3, 4}}, i = 0; for (K k : m[i++]) s += k.v; printf("%d %d\n", s, i);
  return 0;
}
