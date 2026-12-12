/* a local that a parameter or the function's own array gives stores the array's address on one road (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void tail(const char *s, const char **out) { const char *p = s; char buf[4] = "zz"; if (*s == 'x') p = buf; *out = p; }
int main(void) { const char *o; tail("abc", &o); puts(o); return 0; }
