#include <cstdio>
namespace n { struct s { int v; }; template <class F> void print(F f, s x) { printf("%s %d\n", f, x.v); } void print(s x) { printf("one %d\n", x.v); } }
template <class T> void show(T t) { print("a", t); print(t); }
int main() { show(n::s{3}); return 0; }
