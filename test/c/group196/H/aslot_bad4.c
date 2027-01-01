/* a slot's pointer leaves the function */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static char *f(void) { struct V t[2] = {0}; t[0].data = strdup("ab"); return t[0].data; }
int main(void) { char *p = f(); puts(p); free(p); return 0; }
