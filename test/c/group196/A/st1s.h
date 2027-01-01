#ifndef D
#define D 0
#endif
#if D == 0
#undef D
#define D 1
#include "st1s.h"
#elif D == 1
enum { reached = 1 };
#endif
