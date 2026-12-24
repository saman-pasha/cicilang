/* a pointer that names one record for good: the own field that it gave memory is never freed */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *name; int n; };
int main(void) { struct S s = {0}; struct S *p = &s; p->name = strdup("a"); return s.n; }
