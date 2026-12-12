/* A BORROW OF A GLOBAL OWN POINTER FREED (1.6.126): the global keeps the pointer; the read was new memory, and the
   free was its last use */
#include <stdlib.h>
static own char *gbuf;
static void take(own char *p) { free(p); }
int main(void) { gbuf = malloc(8); if (!gbuf) return 1; char *q = gbuf; free(q); return 0; }
