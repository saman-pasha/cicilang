#include <string.h>
#define CLR4(p) memset(p, 0, sizeof(p))
static int f4(int *q) { CLR4(q); return *q; }
#undef CLR4
#define CLR4(p) memset(p, 0, sizeof(*p))
static int g4(int *q) { CLR4(q); return *q; }
#define SAY4(x) printf("%s\n", x)
static int h4(int n) { SAY4(n); return 0; }
#undef SAY4
#define SAY4(x) printf("%d\n", x)
#define VAL4 (299 + 1)
static signed char v4a = VAL4;
#undef VAL4
#define VAL4 (400 + 1)
static signed char v4b = VAL4;
