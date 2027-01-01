#include <stddef.h>
int f(wchar_t *w, const char *s) { char *p = L"abc"; wchar_t *q = "abc"; const char *r = L"x"; w = "abcd"; return 0; }
int g(const char *s); int h(void) { return g(L"ab"); }
