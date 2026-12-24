/* a borrow of a static object's field read after the object is replaced */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
int main(void) { static track<int> t; t = tracked<int>("a", 1); char *p = t.tag; t = tracked<int>("b", 1); puts(p); return 0; }
