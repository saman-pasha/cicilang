/* THE SAME OF __AUTO_TYPE IN C (1.6.219) */
#include <stdio.h>
struct N { int x; }; int z0 = 4;
int main(void) {
  __auto_type s = ({ int s = 1; s + 2; }); struct N p = {8}; { __auto_type x = p.x; s += x; }
  __auto_type a = 3, b = 4; const __auto_type c = 5; __auto_type q = &s; for (__auto_type i = 0; i < 3; i++) s += i;
  __auto_type x1 = (struct N){ .x = 3 };
  printf("%d %d %d %d %d %d\n", s, a, b, c, *q, x1.x); return 0;
}
