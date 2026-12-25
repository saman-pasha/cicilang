#include <stdlib.h>
static const char *names[] = {"a", "b", 0}; static const char *f(int c) { for (const char **p = names; *p; p++) if (**p == c) return *p; return 0; } static const char **g(int c) { const char **p = names; while (*p && **p != c) p++; return p; }
int main(void) { const char **q = g('b'); free((void *) q); return f('a') == 0; }
