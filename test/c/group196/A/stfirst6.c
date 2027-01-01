// (1.6.218) a function that an earlier declaration makes static, defined with no static
#include "stfirst6.h"
int inh(int a) { return a; }
int only(void) { return inh(1); }
int main(void) { return only() - 1; }
