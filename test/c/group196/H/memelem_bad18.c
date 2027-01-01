/* ... by a constant index in the function */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static void second(const struct sub *s) { puts(s[1].ud); }
int main(void) { own struct sub *s = calloc(2, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[1].ud = w; s[0].ud = "z"; } second(s); free(s); return 0; }
