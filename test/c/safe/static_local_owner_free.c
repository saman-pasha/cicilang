/* A BORROW OF A STATIC LOCAL OWN POINTER FREED (1.6.126) */
#include <stdlib.h>
int main(void) { static own char *last; last = malloc(8); char *q = last; free(q); return 0; }
