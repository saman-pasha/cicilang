#include <cstdio>
namespace n { struct w { int k; }; struct s { int v; w x; }; template <class F> void print(F f, s x) { printf("%s %d\n", f, x.v); } void print(s x) { printf("one %d\n", x.v); } void print(w x) { printf("w %d\n", x.k); } }
template <class T> void show(T t) { print("a", t); print(t); print(t.x); }
int main() { show(n::s{3, {4}}); return 0; }
