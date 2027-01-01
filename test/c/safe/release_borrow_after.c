/* A BORROW OF A POINTER THAT A RELEASER FREED (1.6.126) */
#include <stdlib.h>
static void free_str(char **p) { free(*p); }
int main(void) { char *s = malloc(8); char *q = s; if (!s) return 1; free_str(&s); return q[0]; }
