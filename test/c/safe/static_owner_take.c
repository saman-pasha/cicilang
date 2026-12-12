/* A BORROW OF A GLOBAL OWN POINTER GIVEN TO AN OWN PARAMETER (1.6.126): `take' frees it, and the global keeps the pointer;
   it was taken */
#include <stdlib.h>
static own char *gbuf;
static void take(own char *p) { free(p); }
int main(void) { gbuf = malloc(8); if (!gbuf) return 1; char *q = gbuf; take(q); return 0; }
