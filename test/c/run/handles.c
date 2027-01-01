/* handles.c -- what the safe part keeps since 1.6.97: a handle's failure value `(T)-1' tested as a null is -- iconv_open's
   `(iconv_t)-1', mmap's MAP_FAILED --, munmap a closer, and loops whose body holds a label that a goto reaches from before
   the loop: a while's, a for's and a do's, new memory given and freed in each pass among them */
#include <iconv.h>
#include <sys/mman.h>
#include <stdio.h>
#include <stdlib.h>
static int conv(void) {
  iconv_t cd = iconv_open("UTF-8", "ISO-8859-1");
  if (cd == (iconv_t)-1) return 1;
  iconv_close(cd);
  return 0;
}
static int conv2(void) {
  iconv_t cd = iconv_open("UTF-8", "NO-SUCH-CODE");
  if ((iconv_t)-1 != cd) { iconv_close(cd); return 0; }
  return 2;
}
static int map(void) {
  char *p = mmap(0, 4096, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (p == MAP_FAILED) return -1;
  p[0] = 7;
  int r = p[0];
  munmap(p, 4096);
  return r;
}
static int loops(void) {
  int c = 3, n = 0;
  goto in1;
  while (c) { in1: n++; c--; }
  c = 2;
  goto in2;
  for (; c; c--) { in2: n += 10; }
  c = 2;
  goto in3;
  do { in3: n += 100; c--; } while (c);
  c = 2;
  goto in4;
  while (c) { char *q; in4: q = malloc(8); q[0] = 'x'; n += q[0] == 'x' ? 1000 : 0; free(q); c--; }
  return n;
}
int main(void) {
  printf("%d %d %d %d\n", conv(), conv2(), map(), loops());
  return 0;
}
