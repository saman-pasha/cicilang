#include <stdio.h>
static const char *f(void) { static const char *s = __func__; return s; }
static const char *g(void) { static const char *const t[] = { "a", __func__, __FUNCTION__ + 1 }; return t[2]; }
static const char *h(void) { static struct { int n; const char *s; } r = { 2, __PRETTY_FUNCTION__ }; return r.s; }
static const char *k(void) { static const char *s = &__func__[0]; return s; }
static int z(void) { static int n = sizeof __func__; static _Bool b = __func__; return n + b; }
static const char *w(void) { const char *__func; static const void *s = __func__; __func = s; return __func; }
int main(void) { printf("%s %s %s %s %d %s\n", f(), g(), h(), k(), z(), w()); return 0; }
