/* ... over one whose fields were freed */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct mat { own double *a; own char *name; int n; };
static int mk(struct mat *m, int n) { own double *a = calloc(n, sizeof *a); if (!a) return 0; m->a = move(a); m->name = strdup("m"); m->n = n; return 1; }
int main(void) { struct mat m = {0}; if (!mk(&m, 3)) return 1; free(m.a); free(m.name); if (!mk(&m, 4)) { free(m.a); return 1; } free(m.a); free(m.name); return 0; }
