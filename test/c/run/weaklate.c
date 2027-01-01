/* #pragma weak AFTER AN #include OF THE PROGRAM'S OWN HEADER THAT FOLLOWS THE FILE'S OWN __STDC_WANT_* MACRO (1.6.166): the
   header was read in the file's parse, under the configuration at its #include, and that read took the unit's weak names --
   the alias was `call to undeclared function', and a weak definition after it a strong one */
#include <stdio.h>
#define __STDC_WANT_LIB_EXT2__ 1
#include "weaklate.h"
#pragma weak twice_alias = twice
int twice(int x) { return 2 * x; }
#pragma weak weak_def
int weak_def(void);
int weak_def(void) { return 7; }
long table[3] = {4, 5, 6};
#pragma weak table_alias = table
int weaklate_helper(int x) { return x + 1; }
int main(void) {
  printf("%d %d %d %ld\n", twice_alias(21), weak_def(), weaklate_helper(1), table_alias[2]);
  return 0;
}
