/* A header's `2 ^ 8' among its other words, each at its place in the text (1.6.196) */
int b1 __attribute__((bogus1)); static int c1(void) { return 2 ^ 7; }
#include "ht8.h"
int b2 __attribute__((bogus2)); static int c2(void) { return 2 ^ 6; }
#include "ht8b.h"
int main(void) { return c1() + c2(); }
