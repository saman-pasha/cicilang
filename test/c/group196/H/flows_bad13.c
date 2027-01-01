/* a node appended through a pointer to a pointer */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct N { struct N *next; int v; }; static void app(struct N **h, struct N *n) { struct N **p = h; while (*p) p = &(*p)->next; *p = n; }
int main(void) { struct N a = {0, 1}; struct N *h = &a; { struct N b = {0, 2}; app(&h, &b); } printf("%d\n", h->next->v); return 0; }
