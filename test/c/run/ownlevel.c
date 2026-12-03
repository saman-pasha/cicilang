/* ownlevel.c -- __INCLUDE_LEVEL__ and __BASE_FILE__ in the program's own headers (1.6.97), as clang has them: the depth of the
   #include that brought each, 1 and 2, and the file compiled, the name it was given; 0 and this file here */
#include <stdio.h>
#include <string.h>
#include "ownlevel.h"
int main(void) {
  printf("%d %d %d %d %d %d\n", lvl1, lvl2, __INCLUDE_LEVEL__, strcmp(base1, __FILE__) == 0, strcmp(base2, __FILE__) == 0, strcmp(__BASE_FILE__, __FILE__) == 0);
  return 0;
}
