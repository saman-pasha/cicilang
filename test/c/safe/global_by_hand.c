/* A GLOBAL OF AN INSTANCE'S TYPE IS DROPPED AFTER main (1.6.137): dropped by hand, it would be dropped twice */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../run/autodrop.pl"
track<int> g = { 0 };
int main(void) { g = tracked<int>("g", 1); track_int_drop(&g); return 0; }
