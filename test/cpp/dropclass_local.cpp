// A CLASS'S DESTRUCTOR DESTROYS ITS MEMBER THAT HOLDS AN INSTANCE'S OBJECT (1.6.137): the member of a local dropped by
// hand would be dropped twice
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../c/run/autodrop.pl"
struct Named { track<int> t; int n; Named() : n(7) {} };
int main() { Named a; a.t = tracked<int>("a.t", 1); track_int_drop(&a.t); return 0; }
