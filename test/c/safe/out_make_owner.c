/* an allocator's out-parameter given a live owner's address would overwrite it (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int make(char **out) { *out = malloc(4); if (!*out) return -1; strcpy(*out, "abc"); return 0; }
int main(void) { own char *o = strdup("x"); if (make(&o)) return 1; puts(o); free(o); return 0; }
