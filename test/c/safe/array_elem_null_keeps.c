/* a null stored into one element lets go nothing of what the array holds (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct tok { const char *s; int n; };
int main(void) { int x = 1; int *a[2]; { int y = 2; a[0] = &y; a[1] = 0; } printf("%d %d\n", *a[0], x); return 0; }
