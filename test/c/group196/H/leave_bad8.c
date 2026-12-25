/* one road of the callee leaves new memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void some(struct S *s) { free(s->a); if (!s->k) { s->a = strdup("m"); return; } s->a = NULL; }
int main(void) { struct S s = {0}; some(&s); return s.k; }
