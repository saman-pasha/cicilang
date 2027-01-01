/* recordlits.c -- a compound literal's slot holds the borrow that it is given, and a pointer that a local record keeps
   points to the local that its slot borrows (1.6.127). C alone: a compound literal is C's. The literal's value carries
   the borrow -- it leaves by the result's tie, a call takes it by value, an assignment stores it in a local record --,
   and `c.b->data' over `struct ctx c = { &v }' is `v.data', which a call that takes `c.b' may replace. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct tok { const char *s; int n; };
typedef struct buf { own char *data; int n; } buf;
struct ctx { buf *b; };

static struct tok mk(const char *s, int n) tie s { return (struct tok){ s, n }; }
static int count(struct tok t) { return t.n + (int)strlen(t.s); }
static void grow(buf *b, const char *src) { char *n = strdup(src); free(b->data); b->data = n; }
/* a local that is null at its birth and then holds a place in the parameter: its store is the parameter's flow */
static void after(char *s, char **out) { char *p = NULL; p = strchr(s, '='); if (p) *out = p + 1; else *out = s; }

int main(int argc, char **argv) {
    (void)argc;
    struct tok a = mk(argv[0], 4);
    char *m = strdup("heap"); if (!m) return 1;
    struct tok b; b = (struct tok){ m, 2 };
    printf("%d %d %d %s\n", a.n, a.s != 0, count((struct tok){ m, 1 }), b.s);
    free(m);
    buf v = { strdup("ab"), 2 };
    struct ctx c = { &v };
    grow(c.b, "grown");
    puts(c.b->data);
    free(v.data);
    char kv[8] = "k=v"; char *val; after(kv, &val);
    puts(val);
    return 0;
}
