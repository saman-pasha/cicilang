/* a slot read through a pointer after the free through the array */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
int main(void) { struct V t[2] = {0}; struct V *p = &t[1]; p->data = strdup("ab"); char *q = p->data; free(t[1].data); puts(q); return 0; }
