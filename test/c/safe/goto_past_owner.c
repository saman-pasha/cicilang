/* a goto past an own pointer's declaration (1.6.131): the owner is unset at the label, and the memory that it is given there is never freed -- built until 1.6.131 */
#include <stdlib.h>
int main(void) { int n = 0; goto in; { own char *p = malloc(4); in: p = malloc(2); n++; } return n; }
