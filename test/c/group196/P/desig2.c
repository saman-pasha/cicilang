/* a list's designated places in any order (1.6.196): a place given by a member and then whole, an empty union's, a hole at the front */
#include <stdio.h>
struct p { int x, y; int z[2]; };
struct p a[] = { [2].x = 1, [2] = { .y = 7 }, [0].y = 3, [0].x = 4, [4] = { 9 }, [3].z[1] = 5, [3].z[0] = 6 };
int b[] = { [3] = 1, [1] = 2, [3] = 4, 5, [0] = 6, [4] = 7, 8, [5] = 9 };
const char *s[] = { [4] = "e", [1] = "b", "c", [4] = "z", [0] = "a" };
struct q { char k; union { int i; char c; } u; int v; } q = { .v = 3, .u.i = 65, .k = 'q', .u.c = 'B' };
int main(void) {
  for (int i = 0; i < 5; i++) printf("%d %d %d %d\n", a[i].x, a[i].y, a[i].z[0], a[i].z[1]);
  for (int i = 0; i < (int)(sizeof b / sizeof *b); i++) printf("%d ", b[i]);
  for (int i = 0; i < 5; i++) printf("%s ", s[i] ? s[i] : "-");
  printf("\n%c %c %d\n", q.k, q.u.c, q.v);
  return 0;
}
