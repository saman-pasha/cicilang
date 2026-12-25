/* ... freed through a pointer to the element */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct Q { own struct S *in; int z; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("abc"); struct S *s = &v[0]; const char *p = v[0].a; free(s->a); s->a = NULL; puts(p); free(v); return 0; }
