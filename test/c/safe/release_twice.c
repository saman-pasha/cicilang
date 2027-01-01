/* A RELEASER'S ARGUMENT FREED BEFORE (1.6.126): the releaser frees it again, a double free */
#include <stdlib.h>
static void free_str(char **p) { free(*p); }
int main(void) { char *s = malloc(8); if (!s) return 1; free(s); free_str(&s); return 0; }
