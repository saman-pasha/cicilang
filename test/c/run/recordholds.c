/* recordholds.c -- a local record holds the borrows that it is given (1.6.127), built as C and as C++. A pointer member of
   a local record, an element of a local array of pointers and a compound literal's slot hold a borrow of a parameter, of
   an owner or of new memory, as a local pointer does: the holder may not leave with a local's, a read of what it holds
   after the free is refused, and the memory stays its pointer's to give back. A function that stores one parameter's
   borrow through another, or in a global, has a flow that each call answers for. Each was refused: `a borrow stored
   where it cannot be followed', `an owner stored in a plain slot', `no owner behind'. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct tok { const char *s; int n; };
struct outer { struct tok in; int k; };
struct lex { const char *src; const char *cur; };
typedef struct node { char *name; } node;

static char *make(const char *t) { char *p = (char *)malloc(strlen(t) + 1); if (!p) exit(1); strcpy(p, t); return p; }
static int count(const struct tok *t) { return t->n + (int)strlen(t->s); }

/* a parameter's borrow in a local record: by a list and by an assignment */
static int by_list(const char *s) { struct tok t = { s, 3 }; return count(&t); }
static int by_assign(const char *s) { struct tok t; t.s = s; t.n = 2; return count(&t); }

/* a record with a parameter's borrow leaves by the result's tie */
static struct tok mk(const char *s, int n) tie s { struct tok t = { s, n }; return t; }
static const char *first(const struct tok *t) tie t { return t->s; }

/* flows: a parameter's borrow stored through another parameter, through a second call, and in a global */
static void fill(struct tok *t, const char *s) { t->s = s; t->n = 1; }
static void init(struct tok *t, const char *s) { fill(t, s); t->n = 7; }
static void lex_init(struct lex *l, const char *src) { l->src = src; l->cur = src; }
static int lex_next(struct lex *l) { if (!*l->cur) return -1; return *l->cur++; }
static const char *gname;
static void set_name(const char *s) { gname = s; }
static void keep(node *n, char *s) { n->name = s; }
/* ... and through an out-parameter, of a place that the function finds in its argument */
static int parse(const char *s, const char **end) { int v = 0; while (*s >= '0' && *s <= '9') v = v * 10 + (*s++ - '0'); *end = s; return v; }
static void split(char *s, char **left, char **right) {
    char *p = strchr(s, '=');
    if (p) { *p = 0; *right = p + 1; } else *right = s;
    *left = s;
}

int main(int argc, char **argv) {
    (void)argc;
    printf("%d %d\n", by_list("abc"), by_assign("ab"));
    struct tok a = mk(argv[0], 4);
    const char *via = first(&a);
    printf("%d %d %d\n", a.n, a.s != 0, via != 0);

    /* new memory's pointer and an owner's, held and read before the free */
    char *m = make("heap");
    struct tok h = { m, 1 };
    own char *o = make("owned");
    struct tok k; k.s = o; k.n = 2;
    printf("%s %s\n", h.s, k.s);
    struct tok c = h;                                   /* a copy holds what its source holds */
    struct tok lit = { "x", 1 }, lit2 = lit;
    printf("%s %s %d\n", c.s, lit2.s, lit2.n);
    h.s = "let go";                                     /* the slot holds static storage now */
    free(m);
    printf("%s\n", h.s);
    free(o);

    /* a member of a member, an array of pointers, an array of records */
    struct outer out; out.in.s = argv[0]; out.in.n = 1; out.k = 2;
    const char *names[2] = { argv[0], "x" };
    struct tok rows[2]; rows[0].s = "r0"; rows[0].n = 0; rows[1].s = names[1]; rows[1].n = 1;
    printf("%d %d %s %s\n", out.in.n + out.k, names[0] != 0, rows[0].s, rows[1].s);

    /* flows */
    struct tok f1; fill(&f1, argv[0]);
    char *q = make("q");
    struct tok f2; init(&f2, q);
    printf("%d %d %s\n", f1.n, f2.n, f2.s);
    free(q);
    struct lex l; lex_init(&l, "ab");
    int sum = 0, ch;
    while ((ch = lex_next(&l)) >= 0) sum += ch;
    set_name("static"); printf("%d %s\n", sum, gname);
    set_name(argv[0]); printf("%d\n", gname != 0);
    const char *rest; int v = parse("12ab", &rest);
    char text[8] = "a=b"; char *left, *right; split(text, &left, &right);
    printf("%d %s %s %s\n", v, rest, left, right);

    /* the programs of borrow_stored.c, owner_stored.c, param_stored.c and shadow_store.c, refusals until 1.6.127 */
    own char *s = make("own");
    node n; char *p = s; n.name = p;
    node n2; n2.name = s;
    printf("%s %s\n", n.name, n2.name);
    free(s);
    char *par = make("par");
    node n3; keep(&n3, par);
    printf("%s\n", n3.name);
    free(par);
    own int *arr[2] = { NULL, NULL };
    arr[0] = (int *)malloc(sizeof(int)); if (!arr[0]) return 1; *arr[0] = 5;
    int *e = arr[0];
    { int *arr[2] = { e, e }; printf("%d\n", *arr[1]); }
    return 0;
}
