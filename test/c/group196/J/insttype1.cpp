// a member type that an argument has not, in an instance (1.6.214)
struct S { int a; };
template<class T> struct TT { int k;
  typename T::qq a; };
int f() { return 0; }
TT<int> t1;
int g() { TT<long> t2; return 0; }
TT<S> t3;
int h() { TT<S> t4; return 0; }
template<class T> int tf(T a) { typename T::zz b; return 0; }
int k(S s) { return tf(1) + tf(s); }
template<class T> struct TB : T::bb { };
TB<S> tb;
