#include "dg4.h"
int g(void) { signed char c = 300; return c; }
#pragma clang diagnostic pop
int main(void) { signed char c = 300; return c + h() + g(); }
