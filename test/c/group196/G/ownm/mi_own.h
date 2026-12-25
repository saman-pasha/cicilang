#if 1
#define A 1
#define A 2
static int f(void);
#include <stdio.h>
void h(void) { printf("%s\n", 3); }
int a;
#include <no/such.h>
#endif
