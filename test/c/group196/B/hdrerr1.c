/* the errors of a header after a word of the same header: its #include said once (1.6.196) */
#include "hdrerr1.h"
int bad5(void) { signed char c = 300; return c + nope4; }
int main(void) { return 0; }
