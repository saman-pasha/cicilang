/* two macro files' C headers that define one name, with no shared guard (1.6.196) */
#include <stdio.h>
#include "mdef_ma.pl"
#include "mdef_mb.pl"
int main(void) { printf("%d %d\n", aone(1), atwo(1)); return 0; }
