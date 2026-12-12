/* A BORROW OF A GLOBAL OWN POINTER READ AFTER A STORE INTO IT (1.6.126): the store frees what the slot held */
#include <stdlib.h>
static own char *gbuf;
int main(void) { gbuf = malloc(4); char *q = gbuf; gbuf = malloc(8); return q[0]; }
