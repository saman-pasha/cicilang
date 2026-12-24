/* a callee that catches its own jumps in the caller's global buffer leaves the buffer at its ended frame: the caller's
   later jump goes there, undefined (C17 7.13.2.1/2), and p is leaked or worse */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static int probe(int k) { if (setjmp(env) != 0) return 1; if (k) longjmp(env, 1); return 0; }
static void work(int k) { if (k) longjmp(env, 1); }
int main(void) {
  if (setjmp(env) != 0) { printf("main\n"); return 0; }
  printf("%d\n", probe(1)); fflush(stdout);
  work(1);
  return 2;
}
