/* posix_memalign's block: a second call over a pointer that holds one throws it away (1.6.128) */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { void *p; if (posix_memalign(&p, 64, 128)) return 1; if (posix_memalign(&p, 64, 256)) return 1; free(p); return 0; }
