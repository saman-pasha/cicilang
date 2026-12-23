#include <stdio.h>
void vf(void); int i; int a[3]; struct S { int x; } s; void *vp; int g(int);
int main(void) {
  printf("%d %d %d %d\n", (int)sizeof(i, a), (int)sizeof(vf()), (int)sizeof(*vf), (int)sizeof(vf));
  printf("%d %d %d\n", (int)sizeof(*vp), (int)sizeof(void), (int)sizeof(*g));
  printf("%d %d %d\n", (int)sizeof(a + 1), (int)sizeof(i ? a : a), (int)sizeof(a));
  printf("%d %d\n", (int)sizeof("abc" + 1), (int)sizeof((char)1 + (char)1));
  return 0;
}
void vf(void) {} int g(int k) { return k; }
