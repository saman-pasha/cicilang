/* the loop leaves the last block */
#include <stdlib.h>
#include <string.h>
int main(void) { char *v[3]; char *a = strdup("a"), *b = strdup("b"), *c = strdup("c"); v[0] = a; v[1] = b; v[2] = c; for (int i = 0; i < 2; i++) free(v[i]); return 0; }
