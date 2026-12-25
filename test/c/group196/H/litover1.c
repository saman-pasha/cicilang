/* a literal over a record whose fields were given away: what it leaves out is null */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct mat { own double *a; own char *name; int n; }; struct two { struct mat x, y; int k; };
static void fr(struct mat *m) { free(m->a); free(m->name); *m = (struct mat){0}; }
int main(void) {
  struct mat m = {0}; m.name = strdup("b"); free(m.a); free(m.name); m = (struct mat){0}; if (m.name) puts(m.name); m.name = strdup("c"); puts(m.name); free(m.a); free(m.name);
  m = (struct mat){.n = 2}; printf("%d %d\n", m.a == NULL, m.name == NULL); free(m.a); m.a = calloc(1, 8); free(m.name); m.name = strdup("d");
  m = (struct mat){.name = move(m.name), .a = move(m.a), .n = 4}; printf("%s %d\n", m.name, m.n); fr(&m); printf("%d\n", m.name == NULL);
  struct two t = {0}; t.x.name = strdup("e"); t.y.name = strdup("f"); free(t.x.name); free(t.x.a); t.x = (struct mat){.n = 7}; printf("%d %s\n", t.x.n, t.y.name); free(t.y.name); free(t.y.a); t = (struct two){{.n = 1}, .k = 3}; printf("%d %d\n", t.x.name == NULL, t.y.name == NULL);
  free(t.x.a); free(t.x.name); free(t.y.a); free(t.y.name); return 0;
}
