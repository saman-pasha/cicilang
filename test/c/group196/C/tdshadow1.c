// 1.6.214: a block's typedef of an outer one's name leaves the outer objects their type
#include <stdio.h>
typedef int T; typedef struct { int a; } U;
T gt = 7; T fn(T x) { return x + 1; }
T outer(T a, U u) {
  T loc = a;
  { typedef long long T; typedef T TT; T z = loc; TT y = z; loc += (T)1; u.a += sizeof(TT);
    { typedef char T; T c = (T)300; loc += c; loc += sizeof(T); y += c; }
    T w = y; loc += w + sizeof(T); typedef long long T; T k = 1; loc += k; }
  T last = sizeof(T); return loc + last + u.a;
}
int main(void) {
  struct { T a; char g; } s = { 1, 'x' }; U u = { 4 };
  { typedef double T; T d = 1.5; s.a = d * 3; gt = d; for (T i = 0; i < 2; i += 0.5) s.a++; }
  printf("%d %d %c %d\n", outer(1, (U){ 2 }), s.a, s.g, gt);
  { typedef struct { int b, c; } U; U v = { 1, 2 }; u.a += v.c; printf("%zu %zu\n", sizeof u, sizeof(U)); }
  { typedef struct U { int z; } *U; struct U k = { 5 }; U q = &k; printf("%d\n", q->z + u.a); }
  { U *p = &u; typedef char *U; U q = "a"; printf("%d\n", q[0] + p->a); }
  { typedef U *U; U q = &u; printf("%d\n", q->a); }
  T T = 4; { T++; } printf("%d %d\n", T, fn(T)); return 0;
}
