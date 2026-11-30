/* FGETS ANSWERS ITS BUFFER (1.6.83): a place in a local array, never memory to free */
#include <stdio.h>
#include <stdlib.h>
int main(void) { char buf[8]; char *r = fgets(buf, 8, stdin); free(r); return 0; }
