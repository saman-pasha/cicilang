/* BSEARCH ANSWERS A PLACE IN THE ARRAY IT SEARCHES (1.6.83): a local array's, which the return outlives */
#include <stdlib.h>
static int icmp(const void *a, const void *b) { return *(const int *)a - *(const int *)b; }
static int *f(void) { int ks[3] = {1, 2, 3}; int k = 2; return bsearch(&k, ks, 3, sizeof(int), icmp); }
int main(void) { return f() != 0; }
