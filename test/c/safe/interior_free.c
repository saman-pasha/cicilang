/* A FREE OF A POINTER INTO NEW MEMORY (1.6.126): `q = p + 1' borrows p and is not its value; `free(q)' was built, and the run
   stopped in free (`invalid pointer') */
#include <stdlib.h>
int main(void) { char *p = malloc(4); if (!p) return 1; char *q = p + 1; free(q); return 0; }
