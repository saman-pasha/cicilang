struct S { int v; S() : v(1) {} }; S mk() { return S(); } template <class T> T id(T x) { return x; }
template <class T> int t() { T k{}; auto a = id(k), *p = &k; auto s = mk(), *q = &s; return a + *p + q->v; }
int main() { int k = 0; auto a = id(k), *p = &k; auto l = [] { return 1; }, *m = &l; return t<int>() + a + *p + (*m)(); }
