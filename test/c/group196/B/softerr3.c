#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { int *a; long b; char c; };
int neg(long v) { return v < 0; }
void *mk(void) { return -5L; }
unsigned char uc(char *p) { return p; }
int early(int c) { if (c) return; return 7; }
void vv(int *p) { return (*p)++; }
int road(int c) { if (c) { puts("a"); return; } puts("b"); return 3; }
int main(void) {
  struct S s = { 5, "abc", 3 };
  long arr[2] = { &s, 4 };
  int x = 1; float *f = &x; int n = 0; vv(&n); road(1); road(0);
  char *c = malloc(4); int (*cmp)(const char *, const char *) = strcmp;
  qsort(c, 4, 1, cmp);
  x = s.a; s.b = s.a; 
  printf("%d %ld %d %d %d %d %d\n", x, s.b, neg(mk()), arr[1] == 4, *(int *)f != 0, early(0), n);
  int r = p2(3, 4.5, 'a'); printf("%d %d\n", r, strlen2("abcd"));
  free(c); return s.a == 5 ? 0 : 3;
}
int p2(int a, double b, int c) { return a + (int)b + c; }
int strlen2(const char *s) { return strlen(s); }
