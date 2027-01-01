#include <stdio.h>
struct s { char c[9]; };
int main(void) {
  int n = 0;
  for (struct s { int a; } x = { 1 }; x.a < 3; x.a++) { struct s y = x; n += y.a + (int) sizeof(struct s); }
  printf("%d %d\n", n, (int) sizeof(struct s));
  for (struct s { long a, b; } x = { 1, 5 }; x.a < 3; x.a++) { struct s *p = &x; n += (int) p->b + (int) sizeof *p; }
  printf("%d %d\n", n, (int) sizeof(struct s));
  for (union q { int i; char c[4]; } u = { 0x41424344 }, v = u; u.i; u.i = 0) { union q w = v; printf("%c %d\n", w.c[0], (int) sizeof(union q)); }
  for (enum e { A = 3, B } k = A; k <= B; k = e(k + 1)) { enum e j = k; printf("%d ", j); }
  putchar('\n');
  return 0;
}
