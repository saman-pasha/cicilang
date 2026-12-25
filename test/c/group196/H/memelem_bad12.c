/* a walk of the elements by a second name */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
int main(void) { own struct sub *s = calloc(3, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[1].ud = w; } s[0].ud = "a"; s[2].ud = "c"; for (struct sub *q = s; q < s + 3; q++) puts(q->ud); free(s); return 0; }
