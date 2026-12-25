/* a compound literal stored into an element gives it its items */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; own char *s = strdup("s"); int n = 0; v[n++] = (struct S){ s, 1 }; v[n++] = (struct S){ .n = 2 }; puts(v[0].a); for (int i = 0; i < 2; i++) free(v[i].a); free(v); return 0; }
