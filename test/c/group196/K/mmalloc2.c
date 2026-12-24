#include <mm_malloc.h>
int main(void) {
  int *p = _mm_malloc(64, 64);
  if (!p) return 1;
  p[1] = 2;
  return p[1];
}
