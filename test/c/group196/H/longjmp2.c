/* a buffer by its place: a member, an element, one behind a parameter; each jump is its own buffer's */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
struct ctx { jmp_buf a, b; int n; };
static struct ctx c;
static jmp_buf es[3];
static void parse(jmp_buf *e, int k) { if (k) longjmp(*e, 1); }
static void step(struct ctx *x, int k) { x->n++; if (k) longjmp(x->b, 2); }
static void two(struct ctx *x, int k) { step(x, k); }
static int member(void) { char *p = NULL; if (setjmp(c.a)) return 1; p = malloc(4); if (!p) return 1; if (setjmp(c.b)) { free(p); return 2; } longjmp(c.b, 1); }
static int elem(void) { char *p = NULL; if (setjmp(es[0])) return 1; p = malloc(4); if (!p) return 1; if (setjmp(es[1])) { free(p); return 3; } longjmp(es[1], 1); }
static int behind(int k) { jmp_buf outer, inner; char *p = NULL; if (setjmp(outer)) return 1; p = malloc(4); if (!p) return 1; if (setjmp(inner)) { free(p); return 4; } parse(&inner, k); free(p); return 5; }
static int whole(int k) { struct ctx x = { .n = 0 }; char *p = NULL; if (setjmp(x.a)) return 1; p = malloc(4); if (!p) return 1; if (setjmp(x.b)) { free(p); return 6; } two(&x, k); free(p); return 7; }
static int through(struct ctx *x, int k) { char *p = NULL; if (setjmp(x->a)) return 1; p = malloc(4); if (!p) return 1; if (setjmp(x->b)) { free(p); return 8; } if (k) longjmp(x->b, 1); free(p); return 9; }
int main(void) {
    struct ctx y = { .n = 0 };
    printf("%d %d %d %d %d %d %d %d\n", member(), elem(), behind(1), behind(0), whole(1), whole(0), through(&y, 1), through(&y, 0));
    return 0;
}
