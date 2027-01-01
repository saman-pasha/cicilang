/* the same over a global */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
static track<int> t;
int main(void) { t = tracked<int>("a", 1); char *p = t.tag; t = tracked<int>("b", 1); puts(p); return 0; }
