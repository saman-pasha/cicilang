/* an element of a heap array that holds memory, given another whole */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
int main(void) { own struct job *a = calloc(2, sizeof *a); if (!a) return 1; a[0].name = strdup("x"); a[1].name = strdup("y"); a[0] = move(a[1]); free(a[0].name); free(a); return 0; }
