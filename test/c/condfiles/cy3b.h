#define CY3_T(t) t
#include "cy3a.h"
#ifdef LATE
CY3_T(int) x;
#else
CY3_T(long) x;
#endif
