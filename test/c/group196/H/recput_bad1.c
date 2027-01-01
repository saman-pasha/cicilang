#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; int n, cap; }; struct value { own struct it *items; int n; };
static void push(struct value *l, struct it *v) { l->items[l->n++] = move(*v); free(v->str); v->str = NULL; }
int main(void) { return 0; }
