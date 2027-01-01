/* a record moved whole out of a local array ends the borrows of the array's fields */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
int main(void) { struct job a[2] = {{0}}; a[0].name = strdup("x"); const char *p = a[0].name; struct job t = move(a[0]); free(t.name); puts(p); return 0; }
