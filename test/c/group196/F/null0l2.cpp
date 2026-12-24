#include <cstdio>
#include <cstddef>
int main() {
  int *q = __null, *r = (int *)(void *)0L, *n = NULL;
  void *v = (void *)0L, *w = NULL;
  const void *c = (void *)0L;
  printf("%d %d %d %d %d %d %d\n", !q, !r, !n, !v, !w, !c, v == (void *)0L);
  printf("%d %zu\n", q == NULL, sizeof((void *)0L));
}
