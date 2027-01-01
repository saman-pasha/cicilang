// (1.6.218) ... by the macros that write the names, a header two deep, a guard and #pragma once, and the main file, which says none
static int a_main = 1;
#include "statinl2.h"
#include "statinl2.h"
inline int in_main(void) { return a_main; }
int in_main(void); int g0(void); int g1(void); int g2(int); int *g3(void);
int main(void) { return g1() + g2(1) + *g3() + g01() + in_main() - 18; }
