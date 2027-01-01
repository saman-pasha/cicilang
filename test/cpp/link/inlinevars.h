#include <cstdio>
inline int cnt() { static int n; std::printf("init %d\n", ++n); return n; }
struct C { int k; C(int a) : k(a) { std::printf("C%d\n", a); } ~C() { std::printf("~C%d\n", k); } };
inline int iv = cnt(); namespace n { inline C c(5); } struct S { static inline int si = cnt(); static inline C sc{7}; }; template <class T> struct T1 { static int v; }; template <class T> int T1<T>::v = cnt();
