// (1.6.218) a static function template declared by one parameter's name and defined by another, two overloads apart
#include <cstdio>
template <class T> static T twice(T);
template <class T> T *twice(T *p) { return p; }
template <class U> U twice(U a) { return a + a; }
template <class T, int N> static int cnt(T (&)[N]);
template <class A, int M> int cnt(A (&)[M]) { return M; }
int other();
int main() { int a[4] = {}; printf("%d %d %d %d\n", twice(4), *twice(&a[1]), cnt(a), other()); }
