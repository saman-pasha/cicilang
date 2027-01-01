// (1.6.218) the header of statinl2.c
#ifndef STATINL2_H
#define STATINL2_H
#include "statinl3.h"
#define GET() hid()
#define INL inline
#define ST static
#include <stdlib.h>
static int hid(void);
ST int tab[3] = { 1, 2, 3 };
struct ops { int (*f)(void); };
static const struct ops the_ops = { hid };
typedef int myt;
INL int g1(void) { return GET() + tab[1]; }
inline int
g2(int a)
{
  if (a) return the_ops.f();
  for (int i = 0; i < 2; i++) a += tab[i];
  return a + abs(a) + deep;
}
static int tent;
static int tent;
inline int *g3(void) {
  static int here;
  return a_main ? &tent : &here; }
static int hid(void) { return 2; }
_Noreturn inline void g4(void) { hid(); exit(1); }
#endif
