/* A BORROW HANDED TO A RELEASER (1.6.126): the releaser frees what the caller does not own */
#include <stdlib.h>
static void free_str(char **p) { free(*p); }
int main(int c, char **v) { char *b = v[0]; free_str(&b); return c; }
