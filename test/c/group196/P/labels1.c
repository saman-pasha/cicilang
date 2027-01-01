/* a function of many labels (1.6.196): gotos forward and back among them, out of loops and past blocks, labels of one name in two
   functions, one in a statement expression, those of a computed goto */
#include <stdio.h>
#define ST(n, to) l##n: r = r * 3 + n; if (++k > 60) goto out; if (r & 1) goto l##to;
static unsigned walk(unsigned r) {
  int k = 0;
  goto l5;
  ST(0, 7) ST(1, 3) ST(2, 9) ST(3, 0) ST(4, 8) ST(5, 2) ST(6, 1) ST(7, 4) ST(8, 6) ST(9, 5)
  for (int i = 0; i < 3; i++) { if (i == 1) goto next; r += (unsigned)i; continue; next: r ^= 5; if (r % 7 == 0) goto l9; }
  { int x = 3; r += (unsigned)x; if (k < 50) goto l0; }
out:
  return r + (unsigned)k;
}
static int again(int n) { int r = 0; l0: r++; if (r < n) goto l0; goto out; l1: r = -1; out: if (r == 0) goto l1; return r; }
static int table(int i) {
  static void *to[] = { &&l0, &&l1, &&l2 };
  int r = 0; goto *to[i];
  l0: r += 1; l1: r += 10; l2: r += 100; return r;
}
int main(void) { printf("%u %u %u\n", walk(1), walk(2), walk(77)); printf("%d %d %d %d %d\n", again(0), again(4), table(0), table(1), table(2)); return 0; }
