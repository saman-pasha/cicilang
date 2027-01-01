#include "hdrattr/unavtype2.h"
Old *p;
int f() { return OLD_A + OLD_B; }
struct Deriv : Old { };
int main() { oldt x = 1; return x; }
