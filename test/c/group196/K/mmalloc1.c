#include <mm_malloc.h>
#include <stdio.h>
int main(void) { int *p = _mm_malloc(64, 64); if (!p) return 1; p[15] = 3; printf("%d %d\n", (int)((unsigned long)p % 64), p[15]); _mm_free(p); return 0; }
