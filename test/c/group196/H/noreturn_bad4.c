#include <stdlib.h>
__attribute__((weak)) void die(int c) { exit(c); }
int main(void) { char *p = malloc(4); if (!p) return 1; p[0] = 1; die(1); return 0; }
