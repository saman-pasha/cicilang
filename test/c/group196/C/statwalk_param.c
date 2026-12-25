#include <stdlib.h>
static char *f(char *p) { if (!p) { char *p = "x"; return p; } return p; } int main(void) { char *q = f(malloc(4)); return q == 0; }
