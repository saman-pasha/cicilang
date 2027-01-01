/* A FREED POINTER WHOSE ADDRESS GOES TO A FUNCTION THAT READS IT (1.6.126): `grow' reallocs `*p', a second free of the
   block; the pointer stays freed, and the call is its use */
#include <stdlib.h>
static void show(char **p) { if (*p) (*p)[0] = 1; }
int main(void) { char *p = malloc(4); if (!p) return 1; free(p); show(&p); p[0] = 2; return 0; }
