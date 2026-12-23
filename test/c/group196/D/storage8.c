/* GNU's global register variable is the register itself, no object: its value read, written, stepped, a pointer's, one that a block's own name hides (1.6.196) */
#include <stdio.h>
register unsigned long sp __asm__("rsp");
register char *spc __asm__("rsp");
static int near(unsigned long a, void *p) { long d = (long)a - (long)p; return d < 4096 && d > -4096; }
static int keeps(void) { unsigned long a = sp; sp = sp; sp += 0; sp -= 0; return a == sp; }
static int hides(void) { int sp = 3; { extern int near2; } return sp + 1; }
int main(void) {
  int here = 1; unsigned long a = sp; char *p = spc;
  printf("%d %d %d %d %d\n", near(a, &here), near((unsigned long)p, &here), near((unsigned long)(spc + 8), &here), keeps(), hides());
  printf("%d %d\n", sp != 0, sp ? 5 : 6);
  return 0;
}
