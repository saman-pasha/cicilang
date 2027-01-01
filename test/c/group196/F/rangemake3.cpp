#include <initializer_list>
extern "C" int printf(const char *, ...);
struct T { int v; T(int x) : v(x) {} }; int main() { for (const T &e : {T(1), T(2)}) printf("%d ", e.v); for (T e : {T(1), T(2)}) printf("%d ", e.v); for (auto &e : {T(3), T(4)}) printf("%d ", e.v); for (int i : {1, 2}) printf("%d ", i); printf("\n"); return 0; }
