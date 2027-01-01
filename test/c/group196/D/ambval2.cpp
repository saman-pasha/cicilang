// ... of templates, where one is the more specialized by another parameter
struct S { int a; }; struct B { int b; }; struct D : B { };
template <class T> int f(T); template <class T> int f(const T &); template <class T> int g(T *, S); template <class T> int g(T, const S &); template <class T> int h(T, B); template <class T> int h(T *, const B &);
struct M { template <class T> int m(T); template <class T> int m(const T &); template <class T> int k(T *, S); template <class T> int k(T, const S &); };
int a(S s, int i) { return f(i); }
int b(S s, int i) { return f(3) + g(&i, s) + g(i, S()); }
int c(D d, int i) { return h(&i, d) + h(&i, B()) + h(i, d); }
int d(S s, M m, const S cs) { return m.m(s) + m.k(&s, s); }
int e(S s, const S cs) { return f(cs) + g(&s, cs); }
