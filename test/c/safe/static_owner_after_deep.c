/* A BORROW OF A GLOBAL OWN POINTER READ AFTER A CALL THAT MAY FREE IT (1.6.126): a callee two calls down frees the slot */
#include <stdlib.h>
static own char *gbuf;
static void drop(void) { free(gbuf); }
static void outer(void) { drop(); }
int main(void) { gbuf = malloc(4); char *q = gbuf; outer(); return q[0]; }
