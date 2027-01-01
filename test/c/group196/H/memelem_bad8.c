/* ... read by a comparison that the C library calls */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static int cmp(const void *a, const void *b) { return strcmp(((const struct sub *)a)->ud, ((const struct sub *)b)->ud); }
int main(void) { own struct sub *s = calloc(2, sizeof *s); if (!s) return 1; { char w[4] = "abc"; s[1].ud = w; s[0].ud = "z"; } qsort(s, 2, sizeof *s, cmp); free(s); return 0; }
