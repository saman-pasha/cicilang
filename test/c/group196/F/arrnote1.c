#include <string.h>
struct S {
  struct T { int k[2]; int m; } t;
  int
    a[3];
  int k[4],
      b[2];
  int m,
            n;
};
union U { int k;
  int z[2]; };
int fn(struct S s, union U u) {
  s.a[7] = 1;
  s.k[5] = 1;
  s.b[2] = 3;
  s.t.k[2] = 4;
  u.z[4] = 1;
  return 0;
}
