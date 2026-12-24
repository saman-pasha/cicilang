#include <stdlib.h>
static void keep(void *p) { (void)p; }
static void (*rel)(void *) = free;
void set(void) { rel = keep; }
int main(void) { char *p = malloc(4); if (!p) return 1; p[0] = 1; rel(p); return 0; }
