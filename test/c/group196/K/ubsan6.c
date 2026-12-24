/* ... in a header of the program's own, at its place (1.6.214) */
#include "ubsan6.h"
int dead(int x) { if (x > 5) return 1; __builtin_unreachable(); }
int main(int c, char **v) { int r = hd(2147483647) == 0; r += TWICE(c * 2147483647); r += dead(c + 5); dead(c); return r; }
