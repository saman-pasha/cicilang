/* ownlevel3.c -- __INCLUDE_LEVEL__ through three of the program's own headers, the outer two guarded with a conditional past their
   guard, so that each is read in a run of its own (1.6.101): 1, 2 and 3, as clang has them, and 0 here */
#include <stdio.h>
#include "ownlv3a.h"
#include "ownlv3a.h"
int main(void) {
  printf("%d %d %d %d\n", lv3a, lv3b, lv3c, __INCLUDE_LEVEL__);
  return 0;
}
