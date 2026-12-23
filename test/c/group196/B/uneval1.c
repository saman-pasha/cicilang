#include <stdio.h>
#include <string.h>
int f(char *p) { char a[2];
  int n = sizeof(printf("%s\n", 1));
  n += sizeof(memset(a, 0, 10));
  n += sizeof(p == "x");
  n += sizeof(n << 40);
  n += sizeof(n / 0);
  n += sizeof(p[0] == 700);
  n += sizeof(n == n);
  n += sizeof(!n == 5);
  n += sizeof(n & 1 == 2);
  n += _Alignof(printf("%s\n", 1));
  return n; }
int main(void) { return 0; }
