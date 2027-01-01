/* The definitions of the program's own header that nothing uses: their words are clang's, a form that the compiler lowers not yet
   and a leak refuse no program, and the module holds nothing of them (1.6.196, ir_hdr_trials/4) */
#include <stdio.h>
#include <stdlib.h>
#include "hu3.h"
int main(void) { st s = {3, 0, 0}; printf("%d %s\n", s.n, "one"); return 0; }
