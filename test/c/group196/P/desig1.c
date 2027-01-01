#include <stdio.h>
struct p { int x, y; struct { int k; } ; int z[3]; };
struct p a[] = { [3] = { 1, 2 }, [1].y = 5, [1].x = 6, [3].z[1] = 9, [4] = { .k = 4 }, [0] = { 7 }, [2] = { .z = { [2] = 3, 1 } }, [1].k = 8, [5].z = { 1, 2, 3 } };
int b[] = { 1, 2, [5] = 3, 4, [0] = 9, [2] = 7, [6] = 8, [6] = 10, [1 + 2] = 11 };
union u { int i; char c[4]; double d; } u1 = { .i = 5, .c = { 'a' } }, u2 = { .d = 2.5, .i = 3 };
const char *s[8] = { [7] = "seven", [2] = "two", "three", [0] = "zero" };
int m[3][3] = { [1] = { [2] = 5 }, [0][1] = 2, 3, [2][0] = 7, [1][0] = 4 };
int main(void) {
  static int l[] = { [4] = 4, [2] = 2, 3, 5 };
  for (int i = 0; i < 6; i++) printf("%d %d %d %d %d %d\n", a[i].x, a[i].y, a[i].k, a[i].z[0], a[i].z[1], a[i].z[2]);
  for (int i = 0; i < (int)(sizeof b / sizeof *b); i++) printf("%d ", b[i]);
  printf("\n%d %g\n", u1.c[0], u2.i + 0.0);
  for (int i = 0; i < 8; i++) printf("%s ", s[i] ? s[i] : "-");
  for (int i = 0; i < 9; i++) printf("%d ", m[i / 3][i % 3]);
  for (int i = 0; i < 5; i++) printf("%d ", l[i]);
  printf("\n"); return 0;
}
