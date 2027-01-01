#include <string.h>
#include <stdio.h>
struct S { const char *p; int n; };
static size_t strlen(const S &s) { return s.n; }
static int memcmp(const S &a, const S &b) { return a.n - b.n; }
int main() { S a{"abc", 7}, b{"x", 5}; printf("%d %d %d %d\n", (int)strlen(a), (int)strlen("abcd"), memcmp(a, b), memcmp("a", "a", 1)); size_t (*p)(const char *) = strlen; printf("%d\n", (int)p("xyz")); size_t (*q)(const S &) = strlen; printf("%d\n", (int)q(a)); }
