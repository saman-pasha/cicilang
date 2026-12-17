/* a header's read under a feature flag and under none, one store (1.6.164; the driver gate) */
#include <stdio.h>
#include <flagh.h>
int main(void) { printf("%d\n", FLAGV); return 0; }
