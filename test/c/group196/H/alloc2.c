/* in-out parameters, whose pointee holds memory or a null at the entry, and parameters handed on to such functions */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// a function whose first use of *out is a read: neither an allocator nor a releaser, its store refused
static void append_1(char **out, const char *s) {
    char *old = *out;
    size_t n = old ? strlen(old) : 0;
    char *q = malloc(n + strlen(s) + 1);
    if (!q) exit(1);
    if (old) memcpy(q, old, n);
    strcpy(q + n, s);
    *out = q;
    free(old);
}
static int main1(void) { char *p = NULL; append_1(&p, "ab"); append_1(&p, "cd"); puts(p); free(p); return 0; }
// a function whose first use of *out is a test
static int ensure_2(char **out) { if (*out == NULL) { *out = malloc(4); if (*out == NULL) return -1; (*out)[0] = 'a'; } return 0; }
static int main2(void) { char *p = NULL; if (ensure_2(&p) != 0) return 1; if (ensure_2(&p) != 0) { free(p); return 1; } printf("%c\n", p[0]); free(p); return 0; }
// realloc over *buf, the idiom of a growing buffer
static int grow_3(char **buf, size_t *cap) { size_t n = *cap ? *cap * 2 : 4; char *q = realloc(*buf, n); if (!q) return -1; *buf = q; *cap = n; return 0; }
static int main3(void) { char *p = NULL; size_t c = 0; if (grow_3(&p, &c) != 0) return 1; p[0] = 'a'; if (grow_3(&p, &c) != 0) { free(p); return 1; } printf("%c %zu\n", p[0], c); free(p); return 0; }
static int mk_4(char **o, const char *s) { *o = strdup(s); return *o ? 0 : -1; } static int mk2_4(char **o) { return mk_4(o, "x"); } static int mk3_4(char **o) { int rc = mk2_4(o); if (rc) return rc; (*o)[0] = 66; return 0; }
static int main4(void) { char *p; if (mk3_4(&p) == 0) { puts(p); free(p); } return 0; }
static void fr_5(char **p) { free(*p); *p = NULL; } static void fr2_5(char **p) { fr_5(p); }
static int main5(void) { char *p = strdup("a"); if (!p) return 1; puts(p); fr2_5(&p); return p != NULL; }
struct vec_6 { int *v; size_t n, cap; }; static int push_6(int **v, size_t *n, size_t *cap, int x) { if (*n == *cap) { size_t c = *cap ? *cap * 2 : 2; int *q = realloc(*v, c * sizeof **v); if (!q) return -1; *v = q; *cap = c; } (*v)[(*n)++] = x; return 0; }
static int main6(void) { int *v = NULL; size_t n = 0, c = 0; int s = 0; for (int i = 0; i < 9; i++) if (push_6(&v, &n, &c, i)) { free(v); return 1; } for (size_t i = 0; i < n; i++) s += v[i]; printf("%%d %%zu\n", s, c); free(v); return 0; }
// an allocator that hands its out to asprintf
static int mk_7(char **out, int n) { return asprintf(out, "n%d", n); }
static int main7(void) { char *p; if (mk_7(&p, 3) < 0) return 1; puts(p); free(p); return 0; }
int main(int c, char **v) { (void)c; (void)v; return main1() | main2() | main3() | main4() | main5() | main6() | main7(); }
