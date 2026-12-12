/* strtol's end pointer holds a place in the string: a read after the string's free (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { char *m = strdup("12x"); if (!m) return 1; char *end; long x = strtol(m, &end, 10); free(m); printf("%ld %s\n", x, end); return 0; }
