/* a goto into a for that declares an own pointer (1.6.131): each pass gives the owner new memory over what the last pass left */
#include <stdlib.h>
int main(void) { int n = 0; goto in; for (own char *p = malloc(4); n < 3; n++) { in: p = malloc(2); } return n; }
