template <class T> struct A { static_assert(sizeof(T) == 4, "four"); T t; };
template <class T> struct K { int n; T q; };
template <class T> struct K2 { int n; A<T> q; };
template <class T> struct D : T { };
template <class T> struct R { T *q; };
template <class T> int h2(R<T> *k) { return sizeof(T); }
K2<K<int>> k3;
D<A<short>> d;
K<A<long>> k;
R<A<char>> r;
int v() { return sizeof(*r.q); }
int u(R<A<bool>> *p) { return ::h2(p); }
int main() { return 0; }
