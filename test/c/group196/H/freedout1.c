/* what a block held is read out of it before its free: a list walked, unlinked, a table's elements, the strings of a record */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct n { struct n *next; int v; char *s; };
struct n *mk(int k);
char **words(int *n);
struct n *mk(int k) { static struct n s[3]; s[k].v = k; return &s[k]; }
static int walk(struct n *(*get)(void)) { int t = 0; struct n *p = get(); while (p) { struct n *q = p->next; t += p->v; free(p); p = q; } return t; }
static int cut(struct n *(*get)(void)) { int t = 0; struct n *p = get(); while (p) { struct n *q = p->next; t += p->v; p->next = NULL; free(p); p = q; } return t; }
static struct n *none(void) { return 0; }
static int str(void) { FILE *f = tmpfile(); if (!f) return 1; fputs("ab\n", f); rewind(f); char *l = 0; size_t c = 0; int r = 0; if (getline(&l, &c, f) > 0) r = l[0]; free(l); fclose(f); return r; }
int main(void) { printf("%d %d\n", walk(none) + cut(none), str()); return mk(0)->v; }
