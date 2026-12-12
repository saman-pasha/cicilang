/* A RELEASER CONSUMES ITS ARGUMENT (1.6.126): a function that frees `*p' of its parameter leaves the caller's pointer freed,
   and a write through it after the call is a use after free */
#include <stdlib.h>
static void free_str(char **p) { free(*p); }
int main(void) { char *s = malloc(8); if (!s) return 1; free_str(&s); s[0] = 1; return 0; }
