/* ... by memcpy */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; const char *b; int k; };
int main(void) { struct S s = {0}, t = {0}; s.a = strdup("w"); memcpy(&t, &s, sizeof t); free(s.a); free(t.a); return s.k; }
