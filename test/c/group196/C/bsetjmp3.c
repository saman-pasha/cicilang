#include <stdlib.h>
static void *env[5]; void go(void) { __builtin_longjmp(env, 1); }
int main(void) { char *p; if (__builtin_setjmp(env)) return 1; p = malloc(4); if (p) go(); free(p); return 0; }
