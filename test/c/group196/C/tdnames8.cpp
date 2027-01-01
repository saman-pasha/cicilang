// 1.6.214: unnamed structs that a library header and a block name by typedefs
#include <stdlib.h>
#include <stdio.h>
template <class T> struct Tr { static int n() { return 0; } }; template <> struct Tr<div_t> { static int n() { return 1; } }; template <> struct Tr<ldiv_t> { static int n() { return 2; } }; template <> struct Tr<lldiv_t> { static int n() { return 3; } };
template <class A, class B> constexpr bool same = false; template <class A> constexpr bool same<A, A> = true; template <class T> int kind(T) { return Tr<T>::n(); }
int f(div_t d) { return d.quot; } int f(ldiv_t d) { return (int) d.rem; }
int main() {
  printf("%d %d %d %d %d\n", Tr<div_t>::n(), Tr<ldiv_t>::n(), Tr<lldiv_t>::n(), same<div_t, ldiv_t>, same<ldiv_t, lldiv_t>); printf("%d %d %d %d\n", f(div(7, 2)), f(ldiv(7, 2)), kind(div(1, 1)), kind(ldiv(1, 1)));
  typedef struct { int a; } X; typedef struct { int a; } Y; typedef Y Z; printf("%d %d %d %d\n", same<X, Y>, same<Y, Z>, same<X, X>, same<X *, Y *>);
}
