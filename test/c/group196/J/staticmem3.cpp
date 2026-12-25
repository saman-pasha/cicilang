typedef int *IP; typedef const int CI;
struct S { static const IP p = 0; static CI *q = 0; static const char *const r = "a"; static CI z = 3; typedef double D; static const D d = 1; };
template <class T> struct V { T x; V(T a) : x(a) {} ~V() {} }; struct S2 { static const V<int> v = 3; static const V<V<int>> *w = 0; };
