// a value that a macro's argument throws away, beside the macro's own statement (1.6.214)
#include <ctype.h>
#define ID(x) x
#define TWO(a, b) a; b
#define NOP(x) (x)
int f(int y, int *p) { ID(y);
 ID(*p);
 ID(!y); ID(-y);
 TWO(y, *p);
 NOP(*p); NOP(y);
 isdigit(y);
 if (y) ID(y); else ID(*p);
 return 0; }
