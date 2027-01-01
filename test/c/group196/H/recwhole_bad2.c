/* a parameter's object moved whole and never given a value again */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
static void f(struct job *a) { struct job t = move(*a); free(t.name); }
int main(void) { struct job a = {1, strdup("x")}; f(&a); free(a.name); return 0; }
