/* the struct goes on under another name in the callee: its null at the end is not the one of the call */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void odd(struct S *s) { struct S *v[1] = { s }; free(s->a); s->a = NULL; v[0]->a = strdup("x"); }
int main(void) { struct S s = {0}; odd(&s); return s.k; }
