/* own(fn) of a name that the unit does not declare, at file scope (1.6.138, ck_release_known/3) */
#include <stdio.h>
static own(nothere) FILE *files[2];
int main(void) { return 0; }
