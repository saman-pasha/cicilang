#include "fileorder_h.h"
#warning one
static char g1 = 300;
int f(void) { char c = 300; return c; }
#warning two
static char g2 =
  300;
#warning three
struct S { char m; } s = { 300 };
#warning four
int main(void) { return h1 + h2 + g1 + g2 + f() + s.m; }
#warning five
static char g3 = 300;
