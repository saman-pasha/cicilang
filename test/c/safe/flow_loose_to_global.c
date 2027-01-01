/* a function's flow puts its parameter's borrow in a global: the call may not hand new memory's pointer, which its function frees (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
static const char *g;
static void setg(const char *s) { g = s; }
int main(void) { char *m = strdup("x"); if (!m) return 1; setg(m); puts(g); free(m); return 0; }
