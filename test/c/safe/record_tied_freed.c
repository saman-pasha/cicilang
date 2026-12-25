/* a struct that a function gives back under its tie holds its argument's borrow (1.6.232) */
#include <stdlib.h>
struct L { const char *n; };
struct L same(struct L l) tie l { return l; }
int main(void) {
  own char *o = malloc(2);
  if (!o) return 1;
  o[0] = 0;
  struct L a = { o };
  struct L c = same(a);
  free(o);
  return c.n[0];
}
