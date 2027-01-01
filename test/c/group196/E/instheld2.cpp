template <class T> struct Inc { typename T::type x; int v; };
template <class U> struct S { U u; };
template <class U> struct D : U { };
template <class U> struct N { S<U> s; int k; };
template <class U> struct P { U *u; int k; };
int f0(P<Inc<char>> *q) { return sizeof(*q); }
int f1() { S<Inc<char>> s; return 0; }
int f2() { D<Inc<long>> d; return 0; }
int f3(N<Inc<int>> *n) { return n->k; }
int f4() { N<Inc<int>> n; return n.k; }
int main() { return 0; }
