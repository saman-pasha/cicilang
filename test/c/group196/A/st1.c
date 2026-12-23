// the program's own headers as the file's text: each header's macros, conditions, counts and caps are those that stand at its #include
#include <stdio.h>
#include "st1a.h"
#include "st1c.h"
#define NAME two
#define K 2
#include "st1t.h"
#undef NAME
#undef K
#define NAME three
#define K 3
#include "st1t.h"
#pragma pack(push, 1)
#include "st1p.h"
#pragma pack(pop)
#undef TAG
#define TAG wide
#include "st1p.h"
#include "st1s.h"
int c3 = __COUNTER__;
int main(void) {
  printf("%d %d %d %d %d\n", (int) sizeof(struct sw), sz, big, late, impl());
  printf("%d %d %d %d\n", two(), three(), g_two[1], g_three[1]);
  printf("%d %d\n", (int) sizeof(struct pk), (int) sizeof(struct wide));
  printf("%d %d %d %d %d\n", c0, c1, c2, c3, reached);
  printf("%d %d\n", copied(), (int) sizeof(word_t));
  return 0;
}
