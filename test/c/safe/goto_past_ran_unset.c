/* ... and the owner freed at the label, where the goto's edge gave it no value (1.6.131) */
#include <stdlib.h>
int f(int c) { if (c) goto in; { own char *a = malloc(1); free(a); return 0; in: free(a); } return 1; }
int main(void) { return f(0); }
