/* a second call of an allocator over a pointer that holds its first block throws it away (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int make(char **out) { *out = malloc(4); if (!*out) return -1; strcpy(*out, "abc"); return 0; }
int main(void) { char *p; if (make(&p)) return 1; if (make(&p)) return 1; puts(p); free(p); return 0; }
