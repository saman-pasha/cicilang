// 1.6.214: ... and the use that asks it says its fault, with the line that asked
struct H { typedef int type; };
#ifdef K1
template <class T> struct Q { struct I { static_assert(sizeof(T) == 1, "one"); T t; }; int k; };
Q<int>::I ci; int main() { return ci.t; }
#elif defined K2
template <class T> struct Q { struct I { static_assert(sizeof(T) == 1, "one"); T t; }; int k; };
int main() { Q<int> q; return sizeof(Q<int>::I); }
#elif defined K3
template <class T> struct R { struct I { typename T::type x; }; int k; };
int main() { R<int>::I r; return 0; }
#elif defined K4
template <class T> struct R { union U { typename T::type t; int j; }; U *u; };
int main() { R<int> r; r.u->j = 1; return 0; }
#elif defined K5
template <class T> struct R { union U { typename T::type t; int j; }; U *u; };
int main() { R<int>::U u; return 0; }
#endif
