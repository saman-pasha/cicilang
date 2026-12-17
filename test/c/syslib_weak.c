/* #pragma weak AFTER AN #include THAT FOLLOWS A LIBRARY HEADER WHICH DEFINES A __STDC_WANT_* NAME (1.6.166; the Mac job's
   weakorphans.c over Apple's <sys/cdefs.h>): the own header was read again in the file's parse, under a configuration of its
   own, and that read took the unit's weak names -- `call to undeclared function 'twice_alias'' */
#include <lk_want.h>
#include <stdio.h>
#include "syslib_weak.h"
#pragma weak twice_alias = twice
int twice(int x) { return 2 * x; }
long table[3] = {4, 5, 6};
#pragma weak table_alias = table
#pragma weak weak_def
int weak_def(void);
int weak_def(void) { return 7; }
int syslib_helper(int x) { return x + 1; }
lk_notail int lk_want_fn(int x) { return x * 3; }
int main(void) {
  printf("%d %ld %d %d %d %d\n", twice_alias(21), table_alias[2], weak_def(), syslib_helper(1), lk_want_fn(2), __has_cpp_attribute(nodiscard));
  return 0;
}
