// NULL in a template and in a class template's member (1.6.214)
#include <cstddef>
template <class T> int tg(T a) { int b = NULL; signed char c = 300; return a + NULL; }
template <class T> int th(T a) { int b = 3; b = NULL; b = b + NULL; if (b == NULL) b++; if (NULL) b++; return NULL; }
template <class T> struct S { int m() { return NULL; } int k = NULL; };
int h() { return tg(1) + th(2) + S<int>().m(); }
