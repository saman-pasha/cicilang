// an instance's expressions and types that name a member of an argument which has none (1.6.214)
struct I; struct S { int a; };
template<class T> struct B1 { T a[2]; };
template<class T> struct B2 { T a[T::v]; int k; };
template<class T> struct B3 { static const int q = T::v; };
template<class T> struct B5 { T f(); void g(T a); void h(T, int); T operator+(T); B5(T); };
template<class T> struct B6 { typedef T A[]; A a; };
template<class T> struct B7 { T f(); };
template<class T> struct B8 { T &&r; };
template<class T> struct B9 { T *r; T **s; };
template<class T> struct BA { T const a; };
template<class T> union BB { int k; T a; };
template<class T> struct BC { typedef T *A; typename T::x *p; };
template<class T> struct BD { virtual T f(); T (*p)(); T (&q)[2]; };
template<class T> struct BE { mutable T a; };
B1<I> b1;
B2<S> b2;
B2<int> b2i;
B3<S> b3;
B3<int> b3i;
B5<void> b5;
B6<void> b6;
B7<int()> b7;
B8<void> b8;
B9<int &> b9;
BA<void> ba;
BB<void> bb;
BC<int &> bc;
BC<int> bc2;
BD<int[2]> bd;
BD<void> bd2;
BE<int &> be;
BE<const int> be2;
int f() { B1<void> *p; return p->a[0]; }
int g() { B1<void> *p; return sizeof(B1<void>); }
