#include <cstdio>
namespace n { struct B { int v; }; template <class T> void println(const char *f, const T &t) { std::printf("[%s %d]\n", f, t.v); } }
template <class T> void show(const T &t) { println("{}", t); }
int main() { show(n::B{4}); return 0; }
