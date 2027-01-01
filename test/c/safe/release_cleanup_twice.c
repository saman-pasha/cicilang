/* A CLEANUP'S POINTER FREED BY HAND (1.6.126): the cleanup frees it again at the scope's end */
#include <stdlib.h>
static void free_str(char **p) { free(*p); }
int main(void) { __attribute__((cleanup(free_str))) char *s = malloc(8); if (!s) return 1; free(s); return 0; }
