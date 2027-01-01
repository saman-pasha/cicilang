/* a slot's own pointer to an owner with no move */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
int main(void) { struct V t[2] = {0}; t[0].data = strdup("ab"); own char *v = t[0].data; puts(v); free(v); return 0; }
