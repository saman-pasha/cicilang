#include <string.h>
struct S { const char *p; int n; };
static size_t strlen(const S &s) { return s.n; }
size_t (*g)(const S &) = strlen; size_t (*g2)(const char *) = strlen;
int main() { int (*p)(const char *) = strlen; size_t (*q)(char) = strlen; }
