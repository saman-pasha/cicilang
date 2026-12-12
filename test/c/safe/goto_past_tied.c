/* a goto past the declaration of a pointer with a tie (1.6.131): the tie would hold a pointer of no value to its root */
#include <stdlib.h>
int main(void) { int n = 0; own char *b = malloc(4); goto in; { char *q tie b = b; in: n++; } free(b); return n; }
