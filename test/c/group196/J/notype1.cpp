// a class's and a namespace's member type that is not there (1.6.214)
struct S { int a; }; namespace N { struct Q { int a; }; }
S::kk v1;
N::zz v2;
int f(S::kk p) { return 0; }
struct D1 : S { S::kk m; };
int g() { S::kk a; N::zz b; return sizeof(S::kk); }
S::kk h();
template<class T> struct TT { typename T::qq a; };
TT<S> t1;
