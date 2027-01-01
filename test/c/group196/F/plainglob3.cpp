// a static data member that is no literal type has one error (1.6.214)
template <class T> struct V { T x; V(T a) : x(a) {} ~V() {} }; struct S2 { static const V<int> v = 3; };
