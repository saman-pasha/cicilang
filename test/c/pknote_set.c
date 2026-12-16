#include "pknote_set_h.h"
struct S { char c; int i; };
int main(void) { return sizeof(struct S) == 6 ? 0 : 1; }
