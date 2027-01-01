/* an element of a heap array given another's memory, and the array freed */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
int main(void) { own struct job *a = calloc(2, sizeof *a); if (!a) return 1; a[1].name = strdup("x"); a[0] = move(a[1]); free(a); return 0; }
