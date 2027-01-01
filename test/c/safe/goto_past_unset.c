/* a goto past an own pointer's declaration, the owner freed at the label (1.6.131): it holds no value there -- built until 1.6.131, a free of garbage */
#include <stdlib.h>
int main(void) { int n = 0; goto in; { own char *p = malloc(4); in: free(p); n++; } return n; }
