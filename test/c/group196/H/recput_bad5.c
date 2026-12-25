#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; }; struct vec { own struct it *items; int n, cap; };
static void put(struct vec *l, const struct it *v) { l->items[0] = move(*v); }
int main(void) { return 0; }
