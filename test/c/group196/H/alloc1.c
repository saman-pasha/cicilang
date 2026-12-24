/* functions that give new memory through a parameter: the result by a local, a goto, an enumerator, a call and a test; a block freed on the road of failure */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>
// an allocator that frees on its road of failure and leaves the freed pointer in *out, with no null
static int make_1(char **out, int c) {
    *out = malloc(4);
    if (!*out) return -1;
    if (c > 5) { free(*out); return -1; }
    (*out)[0] = 'a';
    return 0;
}
static int main1(int argc, char **argv) { char *p; if (make_1(&p, argc) != 0) return 1; printf("%c\n", p[0]); free(p); (void)argv; return 0; }
// the same with a goto's label that frees and returns -1
static int make_2(char **out, int c) {
    char *p = malloc(4);
    if (!p) return -1;
    if (c > 5) goto fail;
    p[0] = 'a'; *out = p; return 0;
fail:
    free(p); return -1;
}
static int main2(int argc, char **argv) { char *p; if (make_2(&p, argc) != 0) return 1; printf("%c\n", p[0]); free(p); (void)argv; return 0; }
// an allocator's result that a local carries: the caller's road of failure holds the memory
static int make_3(char **out) { int rc = 0; *out = malloc(4); if (*out == NULL) rc = -1; else (*out)[0] = 'a'; return rc; }
static int main3(void) { char *p; if (make_3(&p) != 0) return 1; printf("%c\n", p[0]); free(p); return 0; }
// an allocator whose result a local carries through a goto's label
static int make_4(char **out) { int rc = -1; char *p = malloc(4); if (!p) goto done; p[0] = 'a'; *out = p; rc = 0; done: return rc; }
static int main4(void) { char *p; if (make_4(&p)) return 1; printf("%c\n", p[0]); free(p); return 0; }
// the result a call computes from what was stored
static int check_5(const char *p) { return p ? 0 : -1; }
static int make_5(char **out) { *out = malloc(4); return check_5(*out); }
static int main5(void) { char *p; if (make_5(&p) != 0) return 1; p[0] = 'a'; printf("%c\n", p[0]); free(p); return 0; }
// an allocator that answers an enumerator, tested against one
enum st_6 { OK_6, NOMEM_6 };
static enum st_6 make_6(char **out) { *out = malloc(4); if (*out == NULL) return NOMEM_6; (*out)[0] = 'b'; return OK_6; }
static int main6(void) { char *q; if (make_6(&q) != OK_6) return 1; printf("%c\n", q[0]); free(q); return 0; }
// an allocator that answers a bool, true where it gave memory
static bool make_7(char **out) { *out = malloc(4); if (!*out) return false; (*out)[0] = 'b'; return true; }
static int main7(void) { char *q; if (!make_7(&q)) return 1; printf("%c\n", q[0]); free(q); return 0; }
static int two_8(char **a, char **b) { *a = malloc(4); if (!*a) return -1; *b = malloc(4); if (!*b) { free(*a); return -1; } (*a)[0] = (*b)[0] = 0; return 0; }
static int main8(void) { char *p, *q; if (two_8(&p, &q) != 0) return 1; printf("%%d\n", p[0] + q[0]); free(p); free(q); return 0; }
static int make_9(char **a, char **b) { int ret = -1; *a = NULL; *b = NULL; if (!(*a = strdup("a"))) goto out; if (!(*b = strdup("b"))) goto fail; ret = 0; goto out; fail: free(*a); *a = NULL; out: return ret; }
static int main9(void) { char *a, *b; if (make_9(&a, &b) < 0) return 1; printf("%%s%%s\n", a, b); free(a); free(b); return 0; }
static int rd_10(char **out, int c) { char *p = malloc(4); int ret = 0; if (!p) return -1; if (c) { ret = -2; goto err; } p[0] = 65; p[1] = 0; *out = p; return 0; err: free(p); return ret; }
static int main10(void) { char *p; int r = rd_10(&p, 0); if (r != 0) return 1; puts(p); free(p); return 0; }
int main(int c, char **v) { (void)c; (void)v; return main1(c, v) | main2(c, v) | main3() | main4() | main5() | main6() | main7() | main8() | main9() | main10(); }
