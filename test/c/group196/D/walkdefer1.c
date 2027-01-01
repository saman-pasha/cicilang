#include <stdlib.h>
struct buf { own char *p; };
char *at(struct buf *b, int i) tie b { char *q = b->p; return q + i 3; }
own char *mk(own char *p) { own char *q = move(p); return move(q) 4; }
int f(int a) {
  char *p = malloc(4);
  defer(p) { free(p); }
  if (!p) return 1;
  p[0] = 1; size_t n = 0;
  for (size_t i = 0; i < 2; i++) n += (size_t) a;
  return a 3;
}
int last(void) { return u1; }
