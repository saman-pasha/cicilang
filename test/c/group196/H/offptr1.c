// a local pointer to an element of an own array: what it gives, frees and reads is the array's
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
int main(int argc, char **argv) {
  own rec *r = calloc(4, sizeof(rec)); if (!r) return 1; int i = argc; (void)argv;
  rec *q = r + 1; q->name = strdup("x"); if (q->name) puts(q->name); free(q->name); q->name = NULL;
  rec *p = &r[1]; p->name = strdup("y"); if (r[1].name) puts(r[1].name); free(r[1].name);
  rec *s = r; s[2].name = strdup("z"); char *t = r[2].name; if (t) puts(t); free(r[2].name);
  rec *u = &r[i + 1]; u[1].name = strdup("w"); (*u).k = 3; u[-1].k = 4; if (u != r) printf("%d %s\n", u->k, u[1].name ? u[1].name : "-"); free(u[1].name);
  free(r); return 0;
}
