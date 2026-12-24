#include <stddef.h>
float f(float x) { x = x 1.5f; return x; }
float g(float x) { return x 1.5L; }
long h(long x) { x = 2LL 3ULL; return x; }
int w(void) { const wchar_t *p = L"a" 3; return L'a' 2; }
int last(void) { return u1; }
