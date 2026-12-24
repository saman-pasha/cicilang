/* a cycle of a backward goto: a write after the jump in the cycle is the next pass's change since the setjmp */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int k) { if (k == 2) longjmp(env, 1); }
int main(void) {
  volatile int n = 0;
  char *p = malloc(4);
  if (!p) return 2;
  p[0] = 'a';
  if (setjmp(env) != 0) { printf("jump %c\n", p[0]); free(p); return 0; }
again:
  n = n + 1;
  work(n);
  free(p); p = malloc(4000);
  if (!p) return 3;
  p[0] = 'b';
  if (n < 3) goto again;
  free(p);
  return 1;
}
