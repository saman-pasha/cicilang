/* C programs that clang builds with its default warnings (1.6.105): each builds here with the same words, and each value is
   clang's -- a pointer of fewer qualifiers and of another sign, a pointer compared with an integer, constants that their targets
   do not hold, a body whose end a path reaches, values thrown away, and code that no path reaches. */
#include <stdio.h>
#include <stdlib.h>
typedef unsigned char u8;
typedef const char *ctext;
unsigned char g1 = 300;
const u8 g2 = 301;
int g3[2] = {1, 2, 3};
static void die(int c) { exit(c); }
static int some(int x) { if (x) return 1; }
static int dies(int x) { if (x > 1) return 2; die(x); }
static int sw(int x) { switch (x) { case 1: return 1; default: die(3); } }
static void bye(int *p) { printf("bye %d\n", *p); }
static char ch(char c) { return c; }
static char r600(void) { return 600; }
static void put(char *s) { printf("put %s\n", s); }
static int unreached(int x) {
  int a[2] = {4, 5};
  if (x > 5) { return 1; x / 0; }
  if (0) { x = x / 0; a[3] = 1; }
  while (0) { x = 1 << 40; }
  x = 0 && (x / 0);
  x += 1 || (x % 0);
  x += 0 ? x / 0 : 1;
  for (;;) { break; x = 3 / 0; }
  const int k __attribute__((cleanup(bye))) = 7;
  return x + a[0] + k;
}
int main(void) {
  const int c = 5;
  const int *pc = &c;
  int *p = pc;
  unsigned *u = p;
  char *s = (unsigned char *)"a";
  ctext t = "x";
  put(t);
  printf("%d %u %c\n", *p, *u, s[0]);
  int x = 3, *q = &x;
  long z = 0;
  printf("%d %d\n", q == z, q < 3);
  unsigned char cc = 302;
  u8 d = 303;
  volatile signed char sc = 200;
  short h = 70000;
  const u8 e = 304;
  printf("%d %d %d %d %d %d %d %d %d\n", g1, g2, cc, d, sc, h, ch(500), r600(), e);
  printf("%d %d %d %d\n", some(1), dies(2), sw(1), g3[0] + g3[1]);
  x == 1;
  x, x;
  (void)x;
  x = (x, 4);
  printf("%d\n", x);
  printf("%d\n", unreached(1));
  return 0;
}
