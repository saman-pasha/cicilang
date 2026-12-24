/* ... and by its address */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
struct tk { track<int> t; int n; };
static int f(const struct tk *t) { return t->n; }
int main(void) { struct tk u = {0}; printf("%d\n", f(&(struct tk){ tracked<int>("a", 1), 2 })); return u.n; }
