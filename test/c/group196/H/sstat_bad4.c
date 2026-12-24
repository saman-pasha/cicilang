/* a static object's whole value copied */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
static int f(void) { static track<int> t; t = tracked<int>("a", 1); track<int> u = t; return u.val; }
int main(void) { return f(); }
