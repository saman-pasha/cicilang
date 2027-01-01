#include <stdlib.h>
int *leaves(void) { int a[4] = {0}; int *p = a; int *q = p++; return q; }
int main(void) { return 0; }
