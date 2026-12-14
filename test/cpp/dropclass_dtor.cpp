// A CLASS'S DESTRUCTOR DESTROYS ITS MEMBER THAT HOLDS AN INSTANCE'S OBJECT AFTER ITS BODY (1.6.137): the member dropped
// by hand in the body is dropped again
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../c/run/autodrop.pl"
struct Bag { track<int> t; Bag() { t = tracked<int>("bag.t", 1); } ~Bag() { track_int_drop(&t); } };
int main() { Bag b; return 0; }
