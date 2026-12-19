/* the program's own header that `#include <aocfg.h>' finds through -I (1.6.182), its value by the includer's macro */
#warning an own header by angle brackets
#ifdef AO_WANT
static int ao_wanted = AO_WANT;
#else
static int ao_wanted = 0;
#endif
#define AO_FROM 7
#define AO_TWICE 1
