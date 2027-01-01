/* a slot's borrow read after its free */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
int main(void) { struct V t[2] = {0}; t[0].data = strdup("ab"); char *p = t[0].data; free(t[0].data); puts(p); return 0; }
