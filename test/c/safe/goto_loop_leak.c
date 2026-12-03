/* goto_loop_leak.c -- a loop's body that a goto enters (1.6.97): the memory of its first pass replaced in the next */
#include <stdlib.h>
int main(void) {
  int c = 2;
  char *q = 0;
  goto in;
  while (c) {
  in:
    q = malloc(8);
    c--;
  }
  free(q);
  return 0;
}
