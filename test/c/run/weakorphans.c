/* weakorphans.c -- GCC's #pragma weak A = B (1.6.96): an alias that the unit does not declare, its name known where its pragma
   and its target both stand -- the pragma before the target and after it, a function's and an object's --, and the weak pragma
   in the program's own header, read raw, which leaves its names null */
#include <stdio.h>
#include "weakorphans.h"
#pragma weak twice_alias = twice
int twice(int x) { return 2 * x; }
long table[3] = {4, 5, 6};
#pragma weak table_alias = table
int later(void) { return 9; }
#pragma weak later_alias = later
int main(void) {
  printf("%d %ld %d\n", twice_alias(21), table_alias[2], later_alias());
#ifdef __ELF__   /* undefined weak names: ELF's linker gives each the address 0; Mach-O's refuses the link (1.6.166) */
  printf("%d %d\n", absent_fn ? 1 : 0, &absent_obj ? 1 : 0);
#else
  printf("0 0\n");
#endif
  return 0;
}
