#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
int main(void) { own struct it *c = NULL; own struct it *d = realloc(c, sizeof *d); if (!d) return 1; free(d->str); free(d); return 0; }
