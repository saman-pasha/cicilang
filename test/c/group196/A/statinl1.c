// (1.6.218) clang's -Wstatic-in-inline: the internal names of a header in its inline functions of external linkage
#include "statinl1.h"
int ev;
int f1(void); int f4(void); int f5(void); int f6(void); int f8(void); int f10(void); int f12(void);
int main(void) { return f3() + f11() + f7(); }
