/* a compound literal of such a type read by its member */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
struct tk { track<int> t; int n; };
int main(void) { struct tk u = {0}; printf("%d\n", ((struct tk){ tracked<int>("a", 1), 2 }).n); return u.n; }
