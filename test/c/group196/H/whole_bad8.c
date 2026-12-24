/* the address of a local in a struct stored whole for the caller */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void put(struct S *s) { char b[4] = "b"; free(s->a); *s = (struct S){ .b = b, .k = 1 }; }
int main(void) { struct S s = {0}; put(&s); puts(s.b); return 0; }
