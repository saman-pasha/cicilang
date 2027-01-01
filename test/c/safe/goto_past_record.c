/* a goto past the declaration of a record with an own field (1.6.131): the field is unset at the label, and what it is given there is never freed */
#include <stdlib.h>
struct S { own char *s; int k; };
int main(void) { int n = 0; goto in; { struct S v = { malloc(4), 1 }; in: v.s = malloc(2); n++; } return n; }
