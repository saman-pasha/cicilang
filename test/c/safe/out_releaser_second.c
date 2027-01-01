/* a function that frees through its second parameter releases the caller's pointer: a read after it (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void drop(int n, char **p) { (void)n; free(*p); }
int main(void) { char *s = strdup("ab"); if (!s) return 1; drop(1, &s); puts(s); return 0; }
