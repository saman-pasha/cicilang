#if !defined(PH_HELPER)
#define PH_HELPER
static int helper(int x) { return x + 1; }
#endif
#include <stddef.h>
extern int ext;
int proto(int);
static int other(int x) { return x + 5; }
