#include <utility>
extern "C" int printf(const char *, ...);
int f(int (&)[3]) { return 1; } int f(const int *) { return 2; }
int g(int (&)[3], int) { return 1; } int g(const int (&)[3], int) { return 2; }
struct S { int m(int (&)[3]) { return 1; } int m(const int (&)[3]) { return 2; } };
template <class T> int t(T (&)[3]) { return 1; } template <class T> int t(const T *) { return 2; }
int main() { int a[3] = {1, 2, 3}; S s; printf("%d %d %d %d %d\n", f(std::move(a)), g(std::move(a), 1), 2, s.m(std::move(a)), t(std::move(a)));
 printf("%d %d %d %d %d\n", f(a), g(a, 1), 1, s.m(a), t(a)); }
