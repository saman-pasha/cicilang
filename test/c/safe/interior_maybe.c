/* A COPY THAT IS ELSEWHERE A POINTER INTO THE MEMORY (1.6.126): a local given `p + 1' on one road is no whole copy on
   the other, and its free is refused */
#include <stdlib.h>
int main(int c, char **v) { char *p = malloc(4); if (!p) return 1; char *q; if (c > 1) q = p + 1; else q = p; free(q); return 0; }
