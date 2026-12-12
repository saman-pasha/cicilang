/* A BORROW OF A GLOBAL OWN POINTER READ AFTER A CALL THAT MAY STORE INTO IT (1.6.126) */
#include <stdlib.h>
static own char *gbuf;
static void refill(void) { gbuf = malloc(8); }
int main(void) { gbuf = malloc(4); char *q = gbuf; refill(); return q[0]; }
