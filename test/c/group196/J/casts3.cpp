// ... in a template, a lambda, a member and a condition
struct S { int a; }; template<class T> struct X { int m(int p, T t) { const T *q = &t; int *r = static_cast<int *>(p); T *w = static_cast<T *>(q); int z = reinterpret_cast<int>(1.5); return r == w; } };
int u(X<int> &x) { return x.m(1, 2); }
template<class T> T *g(int k) {
  return static_cast<T *>(k);
}
int *h() { return g<int>(3); }
int f(int p) { auto l = [=]() mutable { int *q = static_cast<int *>(p); return 1; };
  if (const_cast<int>(p)) return 1; return l(); }
struct Q { int v; int *n() { return static_cast<int *>(v); } };
int gi = reinterpret_cast<int>(2.5);
