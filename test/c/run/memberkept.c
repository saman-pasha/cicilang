/* the members that the rules of a member's faults keep (1.6.90): complete records from headers and from the file, a pointer to the
   record itself and to one declared only, unnamed bit-fields and full-width ones, a flexible array member last, and bounds that clang
   folds -- a const local's, sizeof's, an enumerator's -- beside a block's array of a run-time bound */
#include <stdio.h>
#include <time.h>
#include "memberkept.h"
struct L;
struct M { struct tm t; struct P p; QT q; FILE *f; struct L *l; struct M *next; struct P arr[2]; };
struct L { int v; };
struct N { struct L l; unsigned a : 3, : 0, b : 5; int c : 1; _Bool ok : 1; long long w : 64; };
struct F { int n; int f[]; };
enum { K = 4 };
int gx;
int ga[sizeof(gx) + sizeof(int[2])];
int gb[K * 2];
int main(int argc, char **argv) {
  const int k = 3;
  static int sa[k];
  int va[argc + 1];
  struct M m; struct N n;
  m.p.x = 1; m.arr[1].y = 2; m.next = &m; n.l.v = 3; n.a = 5; n.b = 17; n.c = -1; n.ok = 1; n.w = 1LL << 40;
  va[argc] = 7; sa[2] = 9;
  printf("%d %d %d %d %u %u %d %d %lld\n", m.p.x, m.next->arr[1].y, n.l.v, (int)(sizeof ga / sizeof ga[0]), n.a, n.b, n.c, n.ok, n.w);
  printf("%d %d %d %d\n", (int)(sizeof gb / sizeof gb[0]), va[argc], sa[2], (int)sizeof(struct F) >= (int)sizeof(int));
  return 0;
}
