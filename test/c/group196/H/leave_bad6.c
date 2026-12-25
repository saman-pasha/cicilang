/* a struct written whole: what it held is gone */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int k; };
static void reset(struct S *s) { free(s->a); *s = (struct S){0}; }
int main(void) { struct S s = {0}; s.a = strdup("w"); char *p = s.a; reset(&s); puts(p); return s.k; }
