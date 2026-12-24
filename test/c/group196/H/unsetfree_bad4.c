#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(int c, char **v) { char *p, *q; q = strdup("a"); if (c > 1) p = q; free(p); return 0; }
