/* a record moved out of an element and lost */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
static void f(struct job *a, int i) { struct job t = move(a[i]); t.pri = 0; }
int main(void) { struct job a[2] = {{1, strdup("x")}, {2, NULL}}; f(a, 0); return 0; }
