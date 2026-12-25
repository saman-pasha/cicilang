/* ... whose member was dead at the copy */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
int main(void) { own struct sub *s = calloc(2, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[1].ud = w; } struct sub t = s[1]; puts(t.ud); free(s); return 0; }
