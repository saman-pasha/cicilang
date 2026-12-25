/* a conditional of two struct parameters is no static storage (1.6.232): what it holds is the arguments' */
#include <stdlib.h>
struct L { const char *n; };
struct L pick(struct L l, struct L m, int k) { return k ? l : m; }
int main(void) {
  own char *o = malloc(2);
  if (!o) return 1;
  o[0] = 0;
  struct L a = { o };
  struct L c = pick(a, a, 1);
  free(o);
  return c.n[0];
}
