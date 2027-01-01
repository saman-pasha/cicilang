#include "unnplace.h"
int main(void) { CT y = {1}; char *q = &y; VT v; q = &v; y.a = 2; return 0; }
