#include <sys/stat.h>
#include <cstdio>
template <class T> struct W { T t; }; struct T { int a = 2; };
int main() { struct ::stat st; int r = stat("/", &st); W<struct ::T> w; auto l = [](struct ::T x) -> struct ::T { x.a++; return x; }; std::printf("%d %d %d %d\n", r, S_ISDIR(st.st_mode) ? 1 : 0, w.t.a, l(::T()).a); }
