/* the first element is the pointee */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
int main(void) { own struct sub *s = calloc(3, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[0].ud = w; } puts(s->ud); free(s); return 0; }
