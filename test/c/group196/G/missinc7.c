int f(void) { int u; char c = 300; return c; }
#warning w
#include "nothere.h"
int main(void) { return f(); }
