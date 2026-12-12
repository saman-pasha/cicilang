/* an allocator that stores new memory twice through its out-parameter loses the first block (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int make(char **out) { *out = malloc(4); *out = malloc(8); return *out ? 0 : -1; }
int main(void) { char *p; if (make(&p) != 0) return 1; free(p); return 0; }
