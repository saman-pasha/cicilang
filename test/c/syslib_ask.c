/* THE PROGRAM'S OWN __STDC_WANT_* NAME IS ITS ASK STILL, where a library header's table defines the name too (1.6.166,
   pp_ftm_each_state/1): the header after the program's line is read under it; the line is clang's, `8 6' */
#include <lk_want.h>
#undef __STDC_WANT_LIB_EXT1__
#define __STDC_WANT_LIB_EXT1__ 2
#include <lk_ask.h>
#include <stdio.h>
int lk_ask_two(int x) { return x * 2; }
int main(void) {
  lk_ask_t v = 3;
  printf("%zu %d\n", sizeof v, lk_ask_two((int)v));
  return 0;
}
