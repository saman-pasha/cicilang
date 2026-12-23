#include <string.h>
int m3b(char *a) { memset(a, 3, 0); memset(a, sizeof(a), 0); memset(a, 0, 0); return 0; }
int main(void) { return 0; }
#define Z 0
void m0(char *a, int n) { memset(a, 1, (0)); memset(a, 1, Z); __builtin_memset(a, n, 0); }
#define CLR0(p, v) memset(p, v, 0)
void m1(char *a, int n) { CLR0(a, n); }
