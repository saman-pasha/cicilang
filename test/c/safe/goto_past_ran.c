/* a goto past an own pointer's declaration that another path ran and left by a return (1.6.131): nothing falls through to the label, and its one edge holds no key of the owner */
#include <stdlib.h>
int f(int c) { if (c) goto in; { own char *a = malloc(1); free(a); return 0; in: a = malloc(2); } return 1; }
int main(void) { return f(0); }
