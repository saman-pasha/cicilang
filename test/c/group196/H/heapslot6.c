/* elements moved whole by an index that is no number, and then every element's field freed: a moved one's is null (1.6.214) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct In { own char *a; int n; };
struct S { own char *b; struct In in; };
int main(void) {
    own struct In *v = calloc(3, sizeof *v); own struct S *w = calloc(3, sizeof *w);
    if (!v || !w) { free(v); free(w); return 1; }
    for (int i = 0; i < 3; i++) { v[i].a = strdup("in"); v[i].n = i; w[i].b = strdup("b"); w[i].in.a = strdup("ia"); }
    for (int i = 0; i < 3; i += 2) { struct In t = move(v[i]); printf("%s%d ", t.a ? t.a : "-", t.n); free(t.a); struct S s = move(w[i]); printf("%s%s ", s.b ? s.b : "-", s.in.a ? s.in.a : "-"); free(s.b); free(s.in.a); }
    for (int i = 0; i < 3; i++) { printf("%d%d ", v[i].a == NULL, w[i].in.a == NULL); free(v[i].a); free(w[i].b); free(w[i].in.a); }
    printf("\n"); free(v); free(w); return 0;
}
