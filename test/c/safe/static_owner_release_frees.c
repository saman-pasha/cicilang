/* A RELEASER THAT LEAVES A GLOBAL OWN POINTER FREED (1.6.126): the slot would hold what was freed, and its next store
   would free it again */
#include <stdlib.h>
static own char *gbuf;
static void free_str(char **p) { free(*p); }
int main(void) { gbuf = malloc(4); free_str(&gbuf); return 0; }
