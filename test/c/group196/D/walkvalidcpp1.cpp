struct A { int k; struct N { int v; }; };
namespace n { struct B { int w; }; }
template <class T> T sum(const T *p, int n) { T s = 0; for (int i = 0; i < n; ++i) s += p[i]; return s; }
int f(int x) {
  int v[3] = {1, 2, 3}; A a = {4};
  for (int &e : v) x += e;
  for (auto e : v) x += e;
  A::N m = {5}; n::B b; b.w = m.v;
  int *p = new int[3]{1, 2, 3}; delete[] p;
  int &&r = static_cast<A &&>(a).k;
  if (int k = x; k > 2) x = k;
  auto [q] = a;
  x += x ? v[0] : (int) sizeof(A) + (int) b.w + r + q;
  return x +;
}
template <class T> struct W { T t; int g() { T u = t; return u + ; } };
int last() { return undecl; }
