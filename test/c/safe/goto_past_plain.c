/* a goto past a plain pointer's declaration in a block that no other path reaches (1.6.131): the pointer is a local with no value, and the new memory that the code after the label gives it is never freed -- built until 1.6.131, the declaration not walked */
#include <stdlib.h>
int main(void) { int n = 0; goto in; { char *p = malloc(4); in: p = malloc(2); n++; } return n; }
