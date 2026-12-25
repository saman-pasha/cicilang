struct S { int a, b; };
template <class T> struct T1 : T { template <class... A> T1(long, A... a) : T{a...} {} };
template <class T> struct T2 : T { int n[2]; template <class... A> T2(long, A... a) : n{a...} {} };
template <class T> struct T3 : T { int n; template <class A> T3(long, A a) : n(a) {} };
struct T4 : S { int n; template <class A> T4(long, A a) : n(a) {} };
T1<S> v(1L, 2, 3);
