#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; int n, cap; }; struct value { own struct it *items; int n; };
static void push(struct value *l, struct it *v) { l->items[0] = move(*v); l->items[1] = move(*v); *v = (struct it){0}; }
int main(void) { return 0; }
