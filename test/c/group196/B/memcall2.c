/* ... and by the macro that wrote each (1.6.196) */
#include <string.h>
#define M(f, p) mem##f(p, 0, sizeof(p))
#define S(x) (#x + 1)
#define T(p) (memset(p, 0, sizeof(p)), puts(#p))
int puts(const char *);
int f(char *p, int n) { M(set, p); const char *s = S(a) + n; T(p); return s[0]; }
int g(char *p, int a) { memset(&a, 0, sizeof(a)); T(p); memset(p, 0,
  sizeof(p)); return a; }
int main(void) { return 0; }
