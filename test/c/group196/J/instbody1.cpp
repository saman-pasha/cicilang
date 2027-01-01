// the errors of a template's instances: each statement's, with clang's note of what asked the instance
template<class T> struct X { int m(int p, T t) { T u = "a"; T w = &p; return w; } };
int u(X<int> &x) { return x.m(1, 2); }
template<class T> T g(int k) { T *p = k; return *p; }
int h() { return g<int>(3); }
template<class T> struct X2 { int m(int p, T t) { const T *q = &t; T *w = static_cast<T *>(q);
 return w == q; } };
int u2(X2<int> &x) { return x.m(1, 2); }
template<class T> T *g2(int k) {
  return static_cast<T *>(k);
}
int *h2() { return g2<int>(3); }
template<class T> struct Y { T v; void set(const char *s) { v = s; int k = s; } T get() { T w = v; return &w; } static int st(T a) { return a.x; } };
void u3(Y<int> &y) { y.set("a"); y.get(); }
int u4() { return Y<double>::st(1.0); }
template<class T> int twice(T a) { T b = a; b *= 2; T c = 0.5; return 1; }
template<class T> int outer(T a) { return twice(a) + twice(&a); }
int u5() { return outer(3); }
