/* ... handed to a function that reads the elements */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static void each(const char **v, int n) { for (int i = 0; i < n; i++) if (v[i]) puts(v[i]); }
int main(void) { const char **v = calloc(3, sizeof *v); if (!v) return 1; { char w[4] = "abc"; v[0] = w; v[1] = "x"; } each(v, 2); free(v); return 0; }
