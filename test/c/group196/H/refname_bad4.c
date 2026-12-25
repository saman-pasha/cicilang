#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static void f(struct it *v) { static struct it e; v = &e; free(v->str); v->str = NULL; }
int main(void) { struct it x = {1, strdup("a")}; f(&x); return 0; }
