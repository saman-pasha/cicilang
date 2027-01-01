/* an element copied over another */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
int main(void) { own struct sub *s = calloc(2, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[0].ud = w; s[1] = s[0]; s[0].ud = "x"; } printf("%s\n", s[1].ud); free(s); return 0; }
