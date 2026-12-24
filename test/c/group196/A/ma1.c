#include <stdio.h>
#define ADD(a, b) ((a) + (b))
#define STR(...) #__VA_ARGS__
#define TWICE(x) ADD(x, x)
#define NAME name_one
#include "ma1.h"
int g = ADD(

#ifdef HERE
  1,
#else
  2,
#endif
  /* a comment
     of lines */
#if defined(NAME) && ADD(1, 1) == 2
  30
#elif 1
  40
#else
  50
#endif
);
const char *s = STR(a
#define INNER 7
  b, INNER
#undef STR
  c);
#if 1
int h = ADD(1,
#endif
  2);
int n = TWICE(
#define ADD2 5
  ADD2
);
int late = ADD
  /* none */

  (3, 4);
int nocall = 9;
#define nocall() 11
#define TWO nocall
int main(void) {
  printf("%d\n", ADD(g,
#line 100
    __LINE__));
  printf("%s %d %d %d %d %d\n", s, h, n, late, TWO
  + 1, from_header);
#ifdef QUIET
  printf("no\n");
#else
  printf("%d %s\n", ADD(1,
#ifndef QUIET
   2
#endif
  ), "end");
#endif
  return 0;
}
