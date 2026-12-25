#include <string.h>
struct S { int n; };
static size_t strlen(const S &s) { return s.n; }
int f(int (*)(int));
int main() { f(strlen); }
