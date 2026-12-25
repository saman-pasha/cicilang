/* ... its borrow read after the element was freed */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
struct S { own char *a; int n; };
int main(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; own char *s = strdup("s"); const char *b = s; v[0] = (struct S){ s, 1 }; free(v[0].a); puts(b); free(v); return 0; }
