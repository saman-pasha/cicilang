/* new memory handed to a parameter that a flow stores in a global has no owner (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static const char *g;
static void setg(const char *s) { g = s; }
int main(void) { setg(strdup("x")); puts(g); return 0; }
