/* A BORROW OF A GLOBAL OWN POINTER RETURNED WITH NO TIE (1.6.126): the caller takes an untied pointer result for new
   memory; with `tie gbuf' after the parameters it is a borrow of the slot there */
#include <stdlib.h>
static own char *gbuf;
static char *get(void) { return gbuf; }
int main(void) { gbuf = malloc(4); return get() != 0; }
