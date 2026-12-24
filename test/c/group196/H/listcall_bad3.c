/* ... and thrown away */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
struct tk { track<int> t; int n; };
int main(void) { struct tk u = {0}; (struct tk){ tracked<int>("a", 1), 2 }; return u.n; }
