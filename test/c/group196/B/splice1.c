#include <stdio.h>
int f(int a, int b) {
  if (a = \
      b) return 1;
  if (a = b) return 2;
  printf("%s\n", \
         a);
  printf("%d %s\n", a,
         a);
  return !a == b;
}
int g(int a, int b) { const char *s = "a\
b\q"; if (!a == b) return s[0]; return 0; }
int main(void) { return 0; }
