#include <cstdio>
#include <string>
void out(int *p = NULL, const char *q = 0L);
struct C { int *p; C(int *q = NULL) : p(q) {} void m(int *z = NULL, bool b = NULL, double d = NULL, long l = NULL) { std::printf("%d %d\n", z == nullptr, (int)b); } };
void out(int *p, const char *q) { std::printf("%d %d\n", p == nullptr, q == nullptr); }
template <class T> void t(T *p = NULL) { std::printf("%d\n", p == nullptr); }
int main() { out(); C c; c.m(); t<int>(); auto l = [](char *x = NULL) { return x == nullptr; }; std::printf("%d\n", l()); return 0; }
