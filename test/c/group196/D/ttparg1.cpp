// a member class template as a template template argument, and a template template parameter deduced from an argument of a template-id
extern "C" int printf(const char *, ...);
template <class T> struct O { template <class U> struct In { U u; T t; int a() { return sizeof(U) * 10 + sizeof(T); } }; template <class U> using Al = In<U>; }; template <class T> struct A { T t; int a() { return sizeof(T); } };
template <template <class> class X> int g() { return X<char>().a(); } template <template <class> class... X> int h() { return (X<short>().a() + ... + 0); } template <template <class> class X, class T> int k(X<T>) { return X<T>().a() + 1000; }
template <template <class> class X> struct One { X<int> q; int m() { return q.a(); } }; template <template <class> class X> int j(One<X> o) { return o.m() + 2000; } struct P { template <class U> struct In { int a() { return 77; } }; int f() { return One<In>().m(); } };
template <class T, template <class> class Y> struct W { }; template <class T, template <class> class Y> int f(W<T, Y> &) { return Y<T>().a() + 3000; } template <template <class> class Y> int f(W<char, Y> *, int) { return Y<char>().a() + 4000; }
int main() { W<int, A> w; W<char, O<long>::In> v; printf("%d %d %d %d\n", g<O<int>::In>(), g<A>(), g<O<short>::Al>(), h<O<int>::In, A, O<char>::In>()); printf("%d %d %d %d\n", k(O<int>::In<char>()), One<O<char>::In>().m(), j(One<A>()), j(One<O<long>::In>()));
  printf("%d %d %d %d\n", P().f(), f(w), f(v), f(&v, 1)); return 0; }
