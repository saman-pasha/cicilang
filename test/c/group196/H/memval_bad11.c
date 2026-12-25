/* ... an element copied over the next one in a loop, by indexes that are computed */
#include <stdio.h>
#include <stdlib.h>
struct sub { const char *ud; int n; };
int main(void) { own struct sub *s = calloc(4, sizeof *s); if (!s) return 1; { char w[4] = "ghi"; s[0].ud = w; for (int i = 1; i < 4; i++) s[i] = s[i - 1]; s[0].ud = "x"; } puts(s[2].ud); free(s); return 0; }
