// cicilang's own words: a function that owns keeps the safe part's word, no error of the lowering's beside it (1.6.196)
#include <stdlib.h>
struct B { own int *d; };
void f(void) { struct B b; b.d = malloc(4); }
int g(void) { return nosuch; }
int main(void) { f(); return 0; }
