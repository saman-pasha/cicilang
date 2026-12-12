/* wholecopies.c -- pointers that hold another's value as it is (1.6.126), built as C and as C++. A borrow says whose
   memory a pointer reaches, not where in it; a local that is only ever given a null, another local's value or a call's
   result holds the very value of what it borrows. So a copy's null test tests the pointer that it copies, a free of a
   copy frees it, new memory leaves its block with its copies, and a freed pointer whose address goes to a function that
   stores through it holds what the function stored. Each was refused where clang builds it. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static void init(char **p) { *p = 0; }
static void set_text(const char **p) { *p = "static"; }

int main(void) {
    /* a freed pointer, then a call that stores through its address */
    char *a = (char *)malloc(4);
    if (!a) return 1;
    free(a);
    init(&a);
    puts(a ? "set" : "null");
    const char *w = (const char *)malloc(4);
    if (!w) return 1;
    free((void *)w);
    set_text(&w);
    puts(w);

    /* realloc's result tested through a copy of it */
    char *p = (char *)malloc(4);
    if (!p) return 1;
    char *q = (char *)realloc(p, 8);
    char *t = q;
    if (t == NULL) { free(p); return 1; }
    q[0] = 'a'; printf("%c\n", q[0]);
    free(q);

    /* new memory tested through a copy, and freed through one */
    char *m = (char *)malloc(8);
    char *c = m;
    if (!c) return 1;
    strcpy(m, "copy"); puts(c);
    free(c);

    /* new memory that two copies of an outer scope hold */
    char *x, *y;
    {
        char *in = (char *)malloc(4);
        if (!in) return 1;
        in[0] = 'k'; in[1] = 0;
        x = in; y = in;
    }
    printf("%s %s\n", x, y);
    free(y);                                            /* either copy gives it back */
    return 0;
}
