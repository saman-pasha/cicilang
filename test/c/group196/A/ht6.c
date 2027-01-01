/* An error of the file between two of its headers: a header's words stand at its #include's place, before the error or after it
   (1.6.196, dr_header_before/3) */
#include <stdlib.h>
#include "ht6a.h"
void f(void) { int *p = malloc(4); *p = 1; }
#include "ht6b.h"
int main(void) { return 0; }
