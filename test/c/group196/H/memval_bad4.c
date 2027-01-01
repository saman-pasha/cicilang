/* an element's member read into a local */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
int main(void) { own struct sub *s = calloc(2, sizeof *s); if (!s) return 1; const char *t = ""; { char w[4] = "abc"; s[1].ud = w; t = s[1].ud; } puts(t); free(s); return 0; }
