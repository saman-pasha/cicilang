/* what the unused functions of an own header call, name and lay is the file's still: its functions, its literals, its types (1.6.200) */
#include "hu6.h"
static struct big mk(struct big b) { b.a[1] = 7; return b; }
int main(void) {
  static int calls = 5; struct big b = {{1}}; pk p = {2, "pad"};
  puts("one"); puts("text");
  b = mk(b); calls++;
  printf("%d %.3f %zu %ld %ld %d %zu\n", calls, sin(1.0), strlen("x"), b.a[0], b.a[1], p.k, sizeof p);
  return 0;
}
