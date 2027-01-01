#include <string.h>
#define CLR(p) memset(p, 0, sizeof(p))
int f(int *q) { CLR(q); return *q; }
#undef CLR
#define CLR(p) memset(p, 0, sizeof(*p))
int g(int *q) { CLR(q); return *q; }
int main(void) { return 0; }
