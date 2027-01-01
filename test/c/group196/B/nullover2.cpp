// ... and the calls that one overload takes (1.6.214)
#include <cstddef>
#include <cstdio>
#include <string>
struct M { int k(int) { return 1; } int k(char *) { return 2; } M(int) {} M(int *) {} int j(const char *) const { return 1; } int j(double) const { return 2; } };
int f(int *) { return 1; } int f(std::nullptr_t) { return 2; }
int g(int, char *) { return 1; } int g(int, bool, int) { return 2; }
int h(bool) { return 1; } int h(const char *) { return 2; } int v(const void *) { return 1; } int v(...) { return 2; }
int w(const std::string &) { return 1; } int w(int) { return 2; }
int main() { M m(0); printf("%d %d %d %d %d %d %d %d %d\n", m.k(0), m.j(""), f(nullptr), g(0, 0), g(0, 0, 0), h("a"), h(nullptr), v(0), w(0)); int *p = 0; printf("%d\n", f(p)); return 0; }
