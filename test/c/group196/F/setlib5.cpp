#include <string.h>
struct S { const char *p; int n; };
static size_t strlen(const S &s) { return s.n; }
size_t (*g)(const S &) = strlen; size_t (*g2)(const char *) = strlen;
int (*g3)(const S &) = strlen;
double (*g4)(int) = strlen;
struct T { int (*f)(const char *) = strlen; };
int f(int (*)(int));
int main() { int (*p)(const char *) = strlen; size_t (*q)(char) = strlen; p = strlen; f(strlen); }
