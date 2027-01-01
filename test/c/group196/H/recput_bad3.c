#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; int n, cap; }; struct value { own struct it *items; int n; };
static void push(struct value *l, struct it *v) { free(v->str); l->items[l->n++] = move(*v); *v = (struct it){0}; }
int main(void) { return 0; }
