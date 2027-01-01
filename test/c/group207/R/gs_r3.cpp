#include <cstdio>
#include <initializer_list>
struct T { int id; T(int i) : id(i) { printf("+%d ", i); } T(const T &o) : id(o.id + 100) { printf("c%d ", id); } T(T &&o) : id(o.id + 200) { printf("m%d ", id); } ~T() { printf("-%d ", id); } int v() const { printf("v%d ", id); return id; } };
struct R { T xs[2]; const T *begin() const { return xs; } const T *end() const { return xs + 2; } }; struct Q { T a; int k; }; struct W { T a; W(int i, int j) : a(i) {} const T *begin() const { return &a; } const T *end() const { return &a + 1; } };
int use(const T &t) { return t.id; }
int main() {
  for (const T &e : R{{T(1), (T(2).v(), T(3))}}) printf("[%d] ", e.id); printf("\n");
  { R r{{T(4), (T(5).v(), T(6))}}; printf("body "); } printf("\n");
  { const R &r = R{{T(7), (T(8).v(), T(9))}}; printf("body "); } printf("\n");
  for (const T &e : W(T(10).v(), use(T(11)))) printf("[%d] ", e.id); printf("\n");
  { const Q &q = Q{T(12), T(13).v()}; printf("body "); } printf("\n");
  { Q q{T(14), T(15).v()}; printf("body "); } printf("\n");
  { T a[2] = {T(16), (T(17).v(), T(18))}; printf("body "); } printf("\n");
  for (const T &e : {T(19), (T(20).v(), T(21))}) printf("[%d] ", e.id); printf("\n");
  { static R s{{T(22), (T(23).v(), T(24))}}; printf("body "); } printf("\n"); return 0; }
