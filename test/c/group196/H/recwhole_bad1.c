/* a borrow of an element's field read after the record was moved whole */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
static void f(struct job *a, int i) { const char *b = a[i].name; struct job t = move(a[i]); free(t.name); puts(b); }
int main(void) { struct job a[2] = {{1, strdup("x")}, {2, NULL}}; f(a, 0); return 0; }
