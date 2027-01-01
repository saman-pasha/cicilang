/* a struct whose field was freed handed to a function that takes an array and frees each field */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; };
static void rel(struct S *v, int n) { for (int i = 0; i < n; i++) free(v[i].a); } int main(void) { struct S s = { strdup("x"), 1 }; free(s.a); rel(&s, 1); s.a = NULL; return 0; }
