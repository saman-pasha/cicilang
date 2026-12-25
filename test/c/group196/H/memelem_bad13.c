/* ... by a function that steps its pointer */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static void walk(const struct sub *s, const struct sub *e) { for (; s < e; s++) puts(s->ud); }
int main(void) { own struct sub *s = calloc(3, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[1].ud = w; } s[0].ud = "a"; s[2].ud = "c"; walk(s, s + 3); free(s); return 0; }
