#include <cstdio>
template <class T> void show(T t) { println("{}", t); }
template <class F, class T> void println(F f, T t) { printf("%s %d\n", f, (int) t); }
namespace n { struct s { operator int() const { return 4; } }; template <class F> void println(F f, s t) { printf("n %s %d\n", f, (int) t); } }
int main() { show(n::s{}); return 0; }
