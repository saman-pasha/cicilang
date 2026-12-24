/* a list reversed whose first node is an inner block's */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct N { struct N *next; int v; }; static void rev(struct N **h) { struct N *p = 0, *c = *h; while (c) { struct N *n = c->next; c->next = p; p = c; c = n; } *h = p; }
int main(void) { struct N c = {0, 3}; struct N *h = &c; { struct N a = {0, 1}, b = {&a, 2}; c.next = &b; rev(&h); } printf("%d\n", h->v); return 0; }
