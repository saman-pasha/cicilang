#include <stdlib.h>
static char buf[8]; static char *f(int c) { char *p = buf; if (c) p = malloc(4); return p; } int main(void) { char *q = f(1); return q == 0; }
