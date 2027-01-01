/* the array leaves the function with a dead element */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static const char **mk(void) { const char **v = calloc(2, sizeof *v); char w[4] = "abc"; if (!v) return NULL; for (int i = 0; i < 1; i++) v[i] = w; return v; }
int main(void) { const char **v = mk(); if (v) puts(v[0]); free(v); return 0; }
