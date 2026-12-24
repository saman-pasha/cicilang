struct T1 { int n; T1(int k) : n(k) {} T1(const T1 &o) : n(o.n) {} ~T1() {} int size() const { return n; } };
int f(const T1 &s) { T1 t = s; int (^b)(void) = ^{ return t.size(); }; return b(); }
template <class T> T g(T x) { T (^b)(void) = ^{ return x; }; return b(); }
int h() { return g(4); }
