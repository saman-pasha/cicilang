// an instance that is only named is not made (1.6.219): a template's argument, an alias, a typedef, a prototype, an extern object
template <class T> struct P { virtual int f(); };
template <class T> struct Q : P<T> { int f() override; int g() override; };
template <class T> struct A { static_assert(sizeof(T) == 4, "four"); T t; };
template <class T> struct X { A<T> a; };
template <class T> struct R { T *q; int n; };
template <class T> struct K2 { X<T> *p; int n; };
template <class T> struct Z { typedef X<T> type; int k; };
struct Z1 { R<Q<int>> r; };
struct Z2 { Q<int> &x; };
using U = Q<short>;
typedef Q<unsigned> D;
Q<int> *mp();
void tk(Q<int> &);
Q<long> mk(Q<char>);
extern Q<float> eo;
R<Q<bool>> r;
K2<short> k;
R<X<char>> y;
R<A<char>> y2;
Z<bool> z;
int main() { return sizeof(K2<short>) - sizeof(R<X<char>>) + k.n + y.n + y2.n + z.k + r.n; }
