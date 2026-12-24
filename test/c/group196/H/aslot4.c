/* a goto past the array's declaration to a label in its block: its storage has no value there, and nothing at the scope's end reads it */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static void set(struct V *v, const char *s) { free(v->data); v->data = strdup(s); v->n++; }
static void drop(struct V *v) { free(v->data); v->data = NULL; }
static int f(int c) {
    if (c) goto in;
    puts("before");
    struct V t[2];
    memset(t, 0, sizeof t); set(&t[0], "ab"); puts(t[0].data); drop(&t[0]);
in: puts("in");
    return c;
}
static void fill(void) { volatile char b[256]; memset((void *)b, 0x5a, sizeof b); }
int main(void) { fill(); f(1); f(0); fill(); return f(1) - 1; }
