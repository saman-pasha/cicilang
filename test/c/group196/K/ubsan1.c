/* the checks of -fsanitize=undefined (1.6.214; library/ccl_san.pl): each operation's word, its line and its column as clang's runtime prints them */
#include <stdio.h>
#include <limits.h>
#include <stdlib.h>
struct S { int a; char b[3]; int c[2]; };
int add(int a, int b) { return a + b; }
int sub(int a, int b) { return a - b; }
long mul(long a, long b) { return a * b; }
int neg(int a) { return -a; }
int rm(int a, int b) { return a % b; }
int sl(int a, int b) { return a << b; }
int sr(int a, int b) { return a >> b; }
unsigned us(unsigned a, unsigned b) { return a << b; }
int idx(int *p, int i) { int a[4] = {1, 2, 3, 4}; return a[i] + p[0]; }
int mem(struct S *s, int i) { return s->a + s->b[i]; }
int ld(int *p) { return *p; }
void st(int *p, int v) { *p = v; }
char *po(char *p, unsigned long n) { return p + n; }
int fc(double d) { return (int)d; }
unsigned char fcu(float d) { return (unsigned char)d; }
int vl(int n) { char v[n]; return (int)sizeof v; }
int inc(int a) { a++; return a; }
int dec(int a) { --a; a -= 5; a *= 3; return a; }
int lb(_Bool *b) { return *b; }
int bc(unsigned a) { return __builtin_ctz(a) + __builtin_clz(a); }
short sh(short a) { a += 1; a++; return a; }
long idx2(int i, unsigned long j) { static int m[3][5]; return m[i][j]; }
int *addr(int i) { static int m[3]; return &m[i]; }
int main(int argc, char **argv) {
  printf("%d\n", add(INT_MAX, argc));
  printf("%d\n", sub(INT_MIN, argc));
  printf("%ld\n", mul(LONG_MAX, 2));
  printf("%d\n", neg(INT_MIN));
  printf("%d\n", sl(1, 31)); printf("%d\n", sl(-1, 3)); (void)sl(1, 40); (void)sl(1, -1);
  (void)sr(1, 32); (void)us(1, 33);
  int x = 5; idx(&x, 4); idx(&x, -1);
  char *buf = calloc(1, 64); ld((int *)buf); mem((struct S *)buf, 3); mem((struct S *)buf, -1); po(buf, 3); po((char *)16, -17ul); po(0, 1); po(0, 0);
  printf("%d\n", fc(1e10)); fc(-3e9); fc(0.0 / (argc - 1)); fcu(256.5f); fcu(-1.0f); fcu(-0.5f);
  vl(-1 + argc); inc(INT_MAX); dec(INT_MIN); dec(-2000000000);
  *buf = 5; lb((_Bool *)buf); bc(0); printf("%d\n", sh(SHRT_MAX));
  idx2(3, 1); idx2(-1, 7); addr(3); addr(4);
  free(buf); return 0; }
