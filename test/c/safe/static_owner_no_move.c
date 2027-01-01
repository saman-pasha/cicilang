/* A GLOBAL OWN POINTER GIVEN TO AN OWNER WITH NO MOVE (1.6.126): the slot holds it still, and frees it at its next store */
#include <stdlib.h>
static own char *gbuf;
int main(void) { gbuf = malloc(4); own char *mine = gbuf; free(mine); return 0; }
