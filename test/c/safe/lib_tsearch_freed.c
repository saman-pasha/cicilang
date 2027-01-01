/* TSEARCH ANSWERS A NODE OF THE TREE THAT THE LIBRARY KEEPS (1.6.83), never memory for the program to free */
#include <search.h>
#include <stdlib.h>
#include <string.h>
static int scmp(const void *a, const void *b) { return strcmp(a, b); }
int main(void) { void *root = 0; char k[] = "k"; void *n = tsearch(k, &root, scmp); free(n); return 0; }
