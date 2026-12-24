#include <cstdio>
template <class F> struct Fn; template <class R, class A> struct Fn<R(A)> { R (*p)(A); R operator()(A a) const { return p(a); } };
template <class R, class A> R call(Fn<R(A)> f, A a) { return f(a); }
template <class R, class A> Fn<R(A)> mk(R (*p)(A)) { return Fn<R(A)>{p}; }
template <class T> struct Ret; template <class R, class A> struct Ret<R(A)> { typedef R type; typedef A arg; }; template <class R, class A> struct Ret<R (*)(A)> { typedef R type; };
template <class C, class R, class A> struct Mem { typedef R (C::*T)(A); }; struct S { int m(int x) { return x + 1; } };
int dbl(int x) { return 2 * x; } double hlf(int x) { return x / 2.0; }
template <int N> struct K { static const int v = N; }; const int two = 2; typedef int I;
int main() {
  Fn<int(int)> f{dbl}; printf("%d %g\n", f(4), call(mk(hlf), 5)); Ret<double(int)>::type d = 2.5; Ret<int (*)(char)>::type e = 3; printf("%g %d\n", d, e);
  Mem<S, int, int>::T pm = &S::m; S s; printf("%d %d %d\n", (s.*pm)(4), K<(two)>::v, K<I(two)>::v + K<int(3.5)>::v); return 0;
}
