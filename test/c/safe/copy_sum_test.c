/* A COPY'S NULL TEST REFINES THE POINTER, NOT A SUM'S (1.6.126): `t = q + 1' tested null leaves q's memory to give back */
#include <stdlib.h>
int main(void) { char *q = malloc(4); char *t = q + 1; if (!t) return 1; free(q); return 0; }
