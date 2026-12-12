/* a function's flow puts its parameter's borrow in a global: the call may not hand a local's (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static const char *g;
static void setg(const char *s) { g = s; }
static void local(void) { char buf[4] = "ab"; setg(buf); }
int main(void) { local(); puts(g); return 0; }
