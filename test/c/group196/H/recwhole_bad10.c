/* a store of a whole record frees the old one's memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
int main(void) { struct job a[2] = {{0}}; a[0].name = strdup("x"); const char *p = a[0].name; struct job t = {1, strdup("z")}; a[0] = move(t); puts(p); return 0; }
