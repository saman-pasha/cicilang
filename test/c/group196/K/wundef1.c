/* static and inline functions that are used and not defined (1.6.214; -Wundefined-internal, on by default) */
static int s4(void);
static int s5(void);
static int s6(int);
static int s7(void);
static int s8(void);
int k(void) { return sizeof(s6(1)); }
int k2(void) { int (*p)(void) = s7; return p(); }
#include "wundef1.h"
int main(void) { return s4() + s4() + (0 ? s5() : 1); }
