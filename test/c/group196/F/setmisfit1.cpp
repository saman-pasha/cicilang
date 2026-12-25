#include <string.h>
struct S { int n; };
static size_t strlen(const S &s) { return s.n; }
int main() { int (*p)(const char *); p = strlen; }
