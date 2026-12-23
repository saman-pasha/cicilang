#include <cstdio>
template <class T> void show(T t) { foo("{}", t); }
template <class F, class T> void foo(F f, T t) { printf("%s %d\n", f, (int) t); }
namespace n { struct s { operator int() const { return 4; } }; template <class F> void foo(F f, s t) { printf("n %s %d\n", f, (int) t); } }
int main() { show(n::s{}); return 0; }
