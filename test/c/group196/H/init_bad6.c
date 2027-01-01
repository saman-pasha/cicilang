/* a struct that holds nothing handed to a function that frees its field */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void clear(struct S *s) { free(s->a); s->a = NULL; }
int main(void) { struct S s; clear(&s); return 0; }
