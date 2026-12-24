#include "instfile1w.pl"
int other(void) { bx<int> b = {1}; return bx_int_get(&b) + 1000 * bx_int_made; }
