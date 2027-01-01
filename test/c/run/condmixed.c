/* C's conditional of a pointer and an integer, the pointer's type, and of two incompatible pointers (1.6.114; C17 6.5.15/3
   and /6, GNU's as clang takes them) */
#include <stdio.h>
#include <stdlib.h>
void f1(int a) { (void)a; }
void f2(void) {}
int main(int argc, char **argv) {
  int *p = malloc(sizeof(int) * 4);
  int b = argc > 5;
  long q = (long)(b ? 7 : p);
  long r = (long)(!b ? p : 7);
  int *ip = p; float *fp = (float *)p;
  void *v = b ? ip : fp;
  char c0 = 0;
  int *q1 = b ? p : 0L;
  int *q2 = b ? p : (1 - 1);
  int *q3 = b ? p : '\0';
  int *q4 = b ? p : c0;
  void *g = b ? (void *)f1 : (void *)f2;
  printf("%d %d %d\n", q == (long)p, r == (long)p, v == (void *)p);
  printf("%d %d %d %d %d\n", q1 == 0, q2 == 0, q3 == 0, q4 == 0, g != 0);
  free(p);
  return 0;
}
