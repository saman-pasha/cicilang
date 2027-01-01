/* the program's own allocator through an out-parameter: the caller's pointer is new memory to give back (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int make(char **out) { *out = malloc(4); if (!*out) return -1; strcpy(*out, "abc"); return 0; }
int main(void) { char *p; if (make(&p) != 0) return 1; puts(p); return 0; }
