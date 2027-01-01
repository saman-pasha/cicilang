/* a compound literal of such a type as a temporary: its member, its value thrown away */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
struct tk { track<int> t; int n; };
static int f(int n) { return n; }
int main(void) { struct tk u = {0}; printf("%d\n", ((struct tk){ tracked<int>("a", 1), 2 }).n); (struct tk){ tracked<int>("b", 1), 2 }; printf("%d\n", f((struct tk){ tracked<int>("c", 4), 5 }.t.val)); return u.n; }
