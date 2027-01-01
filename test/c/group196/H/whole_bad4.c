/* ... between two locals by their pointers */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
int main(void) { struct S s = {0}, t = {0}; s.a = strdup("w"); struct S *p = &s, *q = &t; *q = *p; free(s.a); free(t.a); return s.k; }
