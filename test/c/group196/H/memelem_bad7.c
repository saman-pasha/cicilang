/* a member of an element */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static void all(const struct sub *s, int n) { for (int i = 0; i < n; i++) puts(s[i].ud); }
int main(void) { own struct sub *s = calloc(2, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[1].ud = w; s[0].ud = "z"; } all(s, 2); free(s); return 0; }
