/* ... one that fills it with zeros */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void zero(struct S *s) { memset(s, 0, sizeof *s); }
int main(void) { struct S s = {0}; s.a = strdup("x"); zero(&s); return s.k; }
