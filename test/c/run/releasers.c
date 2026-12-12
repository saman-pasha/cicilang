/* releasers.c -- functions that free what their parameter points to (1.6.126), built as C and as C++. GCC's cleanup
   attribute hands its function a pointer to the variable (GCC's manual, Common Variable Attributes), and the same
   function is called by hand: `void free_str(char **p) { free(*p); }' was `a borrow consumed: 'p'', where clang builds
   it. Such a function releases its argument: the caller's pointer is freed after the call, null where the function
   leaves a null, and new memory where it stores some. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct node { int v; };
static void reset(char **p, const char *text);          /* defined below its first call */

static void free_str(char **p) { free(*p); }
static void free_null(char **p) { if (*p) { free(*p); *p = NULL; } }
static void free_not(char **p) { if (*p != NULL) free(*p); }
static void close_file(FILE **f) { if (*f) fclose(*f); }
static void free_node(struct node **n) { free(*n); *n = 0; }
static void free_early(char **p) { if (!*p) return; free(*p); *p = NULL; }

static int work(int c) {
    __attribute__((cleanup(free_str))) char *a = (char *)malloc(8);
    __attribute__((cleanup(free_null))) char *b = NULL;
    __attribute__((cleanup(close_file))) FILE *f = fopen("/dev/null", "r");
    __attribute__((cleanup(free_node))) struct node *n = (struct node *)calloc(1, sizeof *n);
    if (!a || !n) return -1;
    if (c > 5) return 1;                                /* each cleanup runs on this road too */
    b = (char *)malloc(4);
    if (!b) return -2;
    strcpy(a, "ab"); b[0] = 'c'; n->v = 7;
    printf("%s %c %d %d\n", a, b[0], n->v, f != NULL);
    return 0;
}

int main(void) {
    char *s = (char *)malloc(8);
    if (!s) return 1;
    strcpy(s, "hand"); puts(s);
    free_str(&s);                                       /* s is freed: nothing more to give back */

    char *t = (char *)malloc(8);
    if (!t) return 1;
    t[0] = 0;
    free_null(&t);                                      /* t is null after it, and may be read */
    printf("%d\n", t == NULL);
    t = (char *)malloc(4);                              /* ... and given memory again */
    if (!t) return 1;
    t[0] = 'n'; printf("%c\n", t[0]);
    free_early(&t);
    printf("%d\n", t == NULL);

    char *u = NULL;
    free_not(&u);                                       /* a null is freed with no harm */

    char *r = NULL;
    reset(&r, "first"); puts(r);                        /* the releaser leaves new memory */
    reset(&r, "second"); puts(r);
    free(r);

    own char *o = (char *)malloc(4);
    if (!o) return 1;
    o[0] = 'o'; printf("%c\n", o[0]);
    free_str(&o);                                       /* an owner's last use */

    printf("%d %d\n", work(1), work(9));
    return 0;
}

static void reset(char **p, const char *text) {
    free(*p);
    *p = (char *)malloc(strlen(text) + 1);
    if (*p) strcpy(*p, text);
}
