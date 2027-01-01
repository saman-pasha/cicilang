/* a local that took an allocating call's result and another value says nothing of the pointer (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { char *p; int r = asprintf(&p, "%d", 3); r = -1; if (r < 0) return 1; puts(p); free(p); return 0; }
