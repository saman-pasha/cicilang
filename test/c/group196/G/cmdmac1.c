/* a macro of the command line that a header defines itself is the header's after it (1.6.196; C17 6.10.3.5): -DBUFSIZ=4 was 4 after <stdio.h> */
#ifdef BUFSIZ
int before = BUFSIZ;
#else
int before = -1;
#endif
#include <stdio.h>
#include <limits.h>
#include "cmdmac1.h"
int after = BUFSIZ;
#undef BUFSIZ
#define BUFSIZ 6
#include <stdlib.h>
#ifndef DEFLT
#define DEFLT 11
#endif
int main(void) { printf("%d %d %d %d %d %d %d\n", before, after, BUFSIZ, INT_MAX, OWN2, DEFLT, EOF); return 0; }
