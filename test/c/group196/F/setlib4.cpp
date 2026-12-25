#include <string.h>
struct S { int n; };
static size_t strnlen(const S &s) { return s.n; }
size_t (*g)(const char *, size_t) = strnlen; size_t (*g1)(const S &) = strnlen;
int main() { size_t (*p)(const char *, size_t) = strnlen; return (int)(p("abc", 9) + g("ab", 9) + g1(S{4})) - 9; }
