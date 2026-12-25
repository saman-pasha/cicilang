/* an element's address handed on */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static void say(const struct sub *s) { puts(s->ud); }
int main(void) { own struct sub *s = calloc(2, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[1].ud = w; } say(&s[1]); free(s); return 0; }
