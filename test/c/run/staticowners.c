/* staticowners.c -- own pointers of static storage (1.6.126), built as C and as C++. A global's own pointer, an own member
   of a global held by value and a static local's own pointer are own slots, an own array of one element each (0.307):
   a store frees what the slot held, `free', `move' and an own parameter take the pointer out and leave a null, the
   value is a borrow of the slot that a store or a call that may store ends, and a borrow leaves a function by its
   result's tie. The check followed none of it: the value was new memory (`plain pointer not consumed'), a second
   store lost the first block, `move(g)' was `move of a non-owner', and a static local's first free was `owner used
   before it was given anything'. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static own char *gbuf;
struct rec { own char *name; int n; };
static struct rec grec;

static char *make(const char *t) { char *p = (char *)malloc(strlen(t) + 1); if (p) strcpy(p, t); return p; }
static void use(const char *q) { puts(q); }
static void take(own char *p) { printf("took %s\n", p); free(p); }
static char *get(void) tie gbuf { return gbuf; }        /* a borrow leaves by the result's tie */
static void set(const char *t) { gbuf = make(t); }
static void free_null(char **p) { if (*p) { free(*p); *p = NULL; } }

static const char *remember(const char *s) tie last {
    static own char *last;                              /* null at birth, and what the last call left */
    free(last);
    last = make(s);
    return last ? last : "";
}

int main(void) {
    gbuf = make("one");
    gbuf = make("two");                                 /* the store frees "one" */
    char *q = gbuf;                                     /* a borrow of the slot */
    use(q);
    use(q + 1);
    use(get());
    set("three");                                       /* a call that stores into the slot */
    use(gbuf);

    own char *mine = move(gbuf);                        /* out of the slot, which is null after */
    printf("%s %d\n", mine, gbuf == NULL);
    free(mine);

    gbuf = make("four");
    gbuf = (char *)realloc(gbuf, 16);
    if (gbuf) use(gbuf);
    take(gbuf);                                         /* an own parameter takes it */
    printf("%d\n", gbuf == NULL);

    gbuf = make("five");
    free_null(&gbuf);                                   /* a releaser that leaves a null */
    printf("%d\n", gbuf == NULL);

    grec.name = make("rec");                            /* an own member of a global record */
    grec.name = make("rec2");
    char *m = grec.name;
    use(m);
    free(grec.name);
    printf("%d\n", grec.name == NULL);

    puts(remember("a"));
    puts(remember("b"));
    const char *r = remember("c");                      /* a borrow of the static local's slot */
    puts(r);

    static own char *keep = NULL;
    char *k = keep;
    if (!k) puts("none");
    return 0;
}
