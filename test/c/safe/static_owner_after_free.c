/* A BORROW OF A GLOBAL OWN POINTER READ AFTER ITS FREE (1.6.126) */
#include <stdlib.h>
static own char *gbuf;
int main(void) { gbuf = malloc(4); char *q = gbuf; free(gbuf); return q[0]; }
