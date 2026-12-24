/* the loop frees one block twice */
#include <stdlib.h>
#include <string.h>
int main(void) { char *v[2]; char *a = strdup("a"); v[0] = a; v[1] = a; for (int i = 0; i < 2; i++) free(v[i]); return 0; }
