/* open_memstream's buffer is the program's to free after the close (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { char *buf; size_t n; FILE *f = open_memstream(&buf, &n); if (!f) return 1; fputs("abc", f); fclose(f); printf("%s %d\n", buf, (int)n); return 0; }
