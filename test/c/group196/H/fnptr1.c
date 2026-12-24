/* calls through a pointer that holds one function for good, each a call of that function */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static void (*const rel)(void *) = free;
static void *(*const get)(size_t) = malloc;
static char *(*dup)(const char *) = strdup;
typedef void (*const relf)(void *);
static relf rel2 = &free;
static void drop(char *q) { (void)q; }
static const char *name(int i) { static const char *t[] = { "a", "b" }; return t[i & 1]; }
static const char *(*const pick)(int) = name;
int main(void) {
    char *p = get(4); if (!p) return 1; strcpy(p, "abc"); puts(p); rel(p);
    char *q = dup("dup"); if (!q) return 1; puts(q); (*rel2)(q);
    void (*const loc)(void *) = free; void (*once)(void *) = free;
    char *r = malloc(3); if (r) { r[0] = 'r'; printf("%c\n", r[0]); } loc(r);
    char *s = malloc(3); if (s) s[0] = 's'; once(s);
    { void (*rel)(char *) = drop; char *t = malloc(2); rel(t); free(t); }
    const char *n = pick(3); puts(n);
    void (*two)(void *) = free; if (n) two = 0; (void)two;
    return 0;
}
