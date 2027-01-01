extern "C" int printf(const char *, ...);
struct V { virtual ~V() {} int v = 1; }; struct W : V { int w = 2; }; struct X { virtual void f() {} };
enum E { e0, e1 }; enum class F : long { f0, f1 }; typedef unsigned long UL; struct P { int a, b; }; union U { int i; float f; };
int g(int k) { return k; }
template <class T, class S> T rc(S s) { return reinterpret_cast<T>(s); }
int main() {
  int i = 5; const int ci = 6; int *pi = &i; const int *pci = &ci; const char *cs = "ab"; void *pv = pi; V *pw = new W; char buf[8] = {1, 2, 3, 4, 5, 6, 7, 8};
  UL u = reinterpret_cast<UL>(pi); int *b = reinterpret_cast<int *>(u);
  long l = reinterpret_cast<long>(cs); (void) l;
  const char *pc = reinterpret_cast<const char *>(pci); (void) pc;
  int j = reinterpret_cast<int &>(i); int k = reinterpret_cast<int>(i); unsigned &un = reinterpret_cast<unsigned &>(i);
  E e = reinterpret_cast<E>(e1); long m = reinterpret_cast<long>(nullptr);
  int (*fp)(int) = g; void *fv = reinterpret_cast<void *>(fp); int (*fq)(int) = reinterpret_cast<int (*)(int)>(fv); auto fr = reinterpret_cast<int (*)(int)>(g);
  int P::*pm = &P::b; long P::*pl = reinterpret_cast<long P::*>(pm); int P::*pn = reinterpret_cast<int P::*>(pl);
  P p = {3, 4}; int *q = const_cast<int *>(pci); const int &cr = i; const_cast<int &>(cr) = 9; volatile int *vp = const_cast<volatile int *>(pi);
  const P cp = {7, 8}; P &rp = const_cast<P &>(cp); const int **ppc = &pci; int **pp = const_cast<int **>(ppc); (void) pp;
  int arr[2] = {1, 2}; const int *ca = const_cast<const int *>(arr); char *bc = const_cast<char *>(cs); (void) bc;
  F f = static_cast<F>(1); int n = static_cast<int>(f); bool bo = static_cast<bool>(pi); bool bn = static_cast<bool>(nullptr);
  W *w = dynamic_cast<W *>(pw); X *x = dynamic_cast<X *>(pw); void *dv = dynamic_cast<void *>(pw); W &wr = dynamic_cast<W &>(*pw);
  int *z = static_cast<int *>(0); int *zn = (int *) 0; int P::*zm = 0; int P::*zc = (int P::*) 0; int P::*zs = static_cast<int P::*>(nullptr);
  unsigned long long *ull = reinterpret_cast<unsigned long long *>(buf); (void) ull; int &&rr = reinterpret_cast<int &&>(i); auto ra = &reinterpret_cast<int (&)[2]>(buf);
  int h = (i = 4), t = (i += 2); (i, j) = 11; (i > 3 ? i : j) = 12; *&i = 13; (*pi)++; p.a = 1; arr[1] = 5; ++i = 20; (i = 3) = 4;
  printf("%d %d %d %u %d %ld %d %d %d %d %d %d\n", *b, j, k, un, (int) e, m, fq(3), fr(4), p.*pn, *q, *vp, rp.b);
  printf("%d %d %d %d %d %d %d %d %d %d %d\n", ca[1], n, bo, bn, w->w, x == nullptr, dv == pw, wr.w, z == zn, zm == nullptr, zc == zs);
  printf("%d %d %d %d %d %d %d %d\n", rr, (int) sizeof *ra, h, t, i, j, arr[1], rc<int *>(rc<UL>(pi)) == pi);
  delete pw; (void) pv;
}
