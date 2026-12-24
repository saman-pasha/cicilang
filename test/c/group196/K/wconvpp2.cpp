template <class X> int tv(X x, long l) { int a = l; char c = a; return a + c + x; }
template <class X> struct B { X x; char m(int i, X y) { x = i; char c = i; return c + y; } int n(long l) { return l; } };
int g(B<int> &b) { return tv(1, 2l) + tv('a', 2l) + b.m(1, 2) + b.n(1); }
template <class X> int un(X x, long l) { int a = l; return a; }
