/* A BLOCK'S ARRAY OF OBJECTS THAT HAVE A DROP DROPS EACH ELEMENT WHERE ITS SCOPE ENDS (1.6.137): an element dropped by
   hand would be dropped twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../run/autodrop.pl"
int main(void) { track<int> a[2]; a[0] = tracked<int>("a0", 1); track_int_drop(&a[0]); return 0; }
