#include <string.h>
struct S { int n; };
static size_t strlen(const S &s) { return s.n; }
struct T { int (*f)(const char *) = strlen; };
int main() { }
