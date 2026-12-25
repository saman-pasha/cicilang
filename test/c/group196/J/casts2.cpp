// casts that convert, in templates, lambdas and the library's own types
#include <cstdint>
#include <cstdio>
#include <cstddef>
struct B { int a; virtual ~B() {} }; struct D : B { int b; }; struct D2 : virtual B { int c; }; enum E { A1, B1 }; enum class EC : unsigned char { X, Y }; typedef int (*FP)(int); int inc(int x) { return x + 1; }
template<class T, class U> T st(U u) { return static_cast<T>(u); }
template<class T, class U> T re(U u) { return reinterpret_cast<T>(u); }
template<class T> T *cc(const T *p) { return const_cast<T *>(p); }
struct Own { int v; const int *get() const { return &v; } int *get() { return const_cast<int *>(static_cast<const Own &>(*this).get()); } };
int main() {
  int x = 5, *p = &x; const int *cp = p; void *v = p; const void *cv = v; char *c = reinterpret_cast<char *>(p); unsigned char *uc = reinterpret_cast<unsigned char *>(c); D d; B *b = &d; int arr[2][2] = {{1, 2}, {3, 4}}; int (*row)[2] = arr;
  int *q = static_cast<int *>(v); const int *cq = static_cast<const int *>(cv); const int *cr = static_cast<const int *>(p); D *dp = static_cast<D *>(b); const D *cdp = static_cast<const D *>(b); B &br = static_cast<B &>(d); D &dr = static_cast<D &>(br);
  int *w = const_cast<int *>(cp); const int *w2 = const_cast<const int *>(p); int &rx = const_cast<int &>(static_cast<const int &>(x)); const int &rc = const_cast<const int &>(x); int **pp = &p; const int *const *cpp = pp; int *const *ipp = const_cast<int *const *>(cpp); int **ppp = const_cast<int **>(cpp);
  std::uintptr_t u = reinterpret_cast<std::uintptr_t>(p); int *z = reinterpret_cast<int *>(u); long l = reinterpret_cast<long>(p); FP f = inc; void *fv = reinterpret_cast<void *>(f); FP f2 = reinterpret_cast<FP>(fv); int same = reinterpret_cast<int>(x); std::uintptr_t un = reinterpret_cast<std::uintptr_t>(nullptr);
  EC e = static_cast<EC>(1); int ei = static_cast<int>(e); E e0 = static_cast<E>(x - 4); int e1 = static_cast<int>(e0); double dd = static_cast<double>(e0); int *np = static_cast<int *>(nullptr), *n0 = static_cast<int *>(0), *n1 = static_cast<int *>(NULL); void *vf = static_cast<void *>(row); int *rp = reinterpret_cast<int *>(row); bool bb = static_cast<bool>(p);
  unsigned &ur = reinterpret_cast<unsigned &>(x); int &&xr = static_cast<int &&>(x); FP f3 = static_cast<FP>(inc); auto lam = [](int *k) { return static_cast<void *>(k); }; int (*ar)[2] = static_cast<int (*)[2]>(vf); const char *s = reinterpret_cast<const char *>(uc); std::nullptr_t nt = static_cast<std::nullptr_t>(nullptr);
  std::printf("%d %d %d %d %d %d %d %d\n", *q, *cq, *cr, dp == &d, cdp == &d, &dr == &d, w == p, w2 == p); std::printf("%d %d %d %d %d %d %d\n", rx, rc, *ipp == p, *ppp == p, z == p, l != 0, f2(4)); std::printf("%d %d %d %d %d %g %d %d %d\n", same, un == 0, ei, e0, e1, dd, np == n0, n1 == 0, bb);
  std::printf("%u %d %d %d %d %d %d\n", ur, xr, f3(1), lam(p) == v, ar[1][0], *rp, s == c); std::printf("%d %d %d %d\n", st<int>(2.5), *re<int *>(v), *cc(cp), *Own{9}.get()); (void)nt; return 0; }
