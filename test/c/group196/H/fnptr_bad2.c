#include <stdlib.h>
static void (*const rel)(void *) = free;
int main(void) { char *p = malloc(4); if (!p) return 1; p[0] = 1; rel(p); rel(p); return 0; }
