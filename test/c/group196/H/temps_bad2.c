/* the value of an assignment over such an object, where C++ copies */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
static track<int> make(int n) { track<int> t = tracked<int>("t", n); return t; }
int main(void) { track<int> a, b; b = a = make(4); printf("%d %d\n", a.val, b.val); return 0; }
