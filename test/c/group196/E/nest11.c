/* a label in a loop after the loop's block's defer: the jump would pass it */
#include <stdio.h>
#include <stdlib.h>
int f(int x) { switch (x) { while (x) { char *p = malloc(2); defer(p) { free(p); }
  case 1: x--; } } return x; }
int main(void) { return f(1); }
