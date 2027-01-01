/* a record stored whole through the pointer */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
int main(void) { own struct sub *s = calloc(1, sizeof *s); if (!s) return 1; { char w[4] = "abc"; *s = (struct sub){ w, 1 }; } puts(s->ud); free(s); return 0; }
