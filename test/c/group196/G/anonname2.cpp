#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <typeinfo>
typedef struct { int a; } TT; void f(TT) {} void f(max_align_t) {} void f(div_t) {}
int main() { TT t; div_t d; max_align_t m; std::printf("%s %s %s %s %s\n", typeid(t).name(), typeid(TT).name(), typeid(d).name(), typeid(div_t).name(), typeid(max_align_t).name()); std::printf("%s\n", typeid(m).name()); f(t); f(d); f(m); }
