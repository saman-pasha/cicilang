/* a chained assignment, a copy given back to its pointer, a pointer read out of new memory (1.6.201) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dirent.h>
static int main1(int c, char **a) { char *p = malloc(4); if (!p) return 1; p = strcpy(p, "x"); free(p); return 0; }
static int main2(int c, char **a) { char *p, *q, *r; r = p = q = strdup("ab"); if (r) r[0] = 'c'; free(q); return 0; }
static int main3(int c, char **a) { char *p, *q, *r; r = p = q = strdup("ab"); free(r); return 0; }
// two pointers given one block by a chained assignment, one freed
static int main4(void) { char *p, *q; p = q = strdup("ab"); puts(q); free(p); return 0; }
static int main5(int c, char **a) { struct dirent **v; int n = scandir(".", &v, 0, 0); if (n < 0) return 1; while (n--) free(v[n]); free(v); return 0; }
struct in_6 { char *s; }; struct n_6 { int k; struct in_6 i; char *a[2]; struct n_6 *next; };
extern struct n_6 *lib_n(void);
static void one_6(void) { struct n_6 *p = lib_n(); if (!p) return; free(p->i.s); free(p->a[1]); struct n_6 *q = p->next; free(p); while (q) { struct n_6 *t = q->next; free(q); q = t; } }
static int main6(int c, char **a) { char *p = malloc(4); char **pp = &p; free(*pp); one_6(); return 0; }
struct n_6 *lib_n(void) { return calloc(1, sizeof(struct n_6)); }
int main(int c, char **v) { (void)c; (void)v; return main1(c, v) | main2(c, v) | main3(c, v) | main4() | main5(c, v) | main6(c, v); }
