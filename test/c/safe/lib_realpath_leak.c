/* REALPATH OF A NULL BUFFER ANSWERS NEW MEMORY (1.6.83): it must be freed */
#include <stdlib.h>
int main(void) { char *r = realpath(".", 0); return r == 0; }
