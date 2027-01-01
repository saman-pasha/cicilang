#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct log { const char *fn; int n; };
static struct log last;
static const char *name(void) { return __func__; }
static void note(const char *f, int n) { last.fn = f; last.n = n; }
static const char *pick(int c) { const char *p; { p = c ? __func__ : "none"; } return p; }
static int cmp(const char *s) { return strcmp(s, __func__) == 0; }
static int old(a, b) int a; char b; { return a + b + sizeof __func__ + sizeof __PRETTY_FUNCTION__; }
int main(void) {
    const char *p = __func__, *q;
    q = __func__;
    note(__func__, 3);
    char buf[sizeof __func__ + 8];
    snprintf(buf, sizeof buf, "%s:%d", __func__, 12);
    struct log l = { __func__, 1 };
    char copy[sizeof __func__] = "main";
    { const char (*r)[sizeof __func__] = &__func__; printf("%zu %s\n", sizeof *r, *r); }
    for (unsigned i = 0; i < sizeof __func__ - 1; i++) putchar(__func__[i]);
    if (!strcmp(__func__, "main") && *__func__ == 'm') puts("");
    char *d = strdup(__func__);
    printf("%s %s %s %d %s %s %s %s %s %d\n", p, q, last.fn, last.n, buf, l.fn, copy, name(), pick(1), cmp("cmp"));
    printf("%s %d\n", d, old(1, 2));
    free(d);
    return 0;
}
