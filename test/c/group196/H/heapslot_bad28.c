/* a borrow of an element's field, the elements freed by a pointer that walks over them */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; v[0].a = strdup("x"); v[1].a = strdup("y"); free(v[1].a); const char *b = v[0].a; for (struct S *s = v; s < v + 2; s++) { free(s->a); s->a = NULL; } puts(b); free(v); return 0; }
