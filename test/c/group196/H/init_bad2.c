/* ... one that writes the struct whole */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
static void reset(struct S *s) { *s = (struct S){0}; }
int main(void) { struct S s = {0}; s.a = strdup("x"); reset(&s); return s.k; }
