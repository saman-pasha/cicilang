extern "C" int printf(const char *, ...);
int a(int *) { return 1; } int a(const int *) { return 2; }
struct V { int d[4]; int n; const int *begin() const { return d; } int *begin() { return d; } const int &at(int i) const { return d[i]; } int &at(int i) { return d[i]; } int *e() { return d + n; } const int *e() const { return d + n; } };
struct N { N *next; int v; V in; const N *nx() const { return next; } N *nx() { return next; } int w() const { return a(&next->v) * 10 + a(&in.d[1]) + a(in.begin()) * 100 + a(&in.at(1)) * 1000; } int w() { return a(&next->v) * 10 + a(&in.d[1]) + a(in.begin()) * 100 + a(&in.at(1)) * 1000; } };
union U { int i; float f; }; struct S2 { U u; struct { int q; }; enum { K = 3 } k; int bits : 4; int arr[2][2]; int (*fp)(int); const char *s; char c[3]; };
int g(char *) { return 1; } int g(const char *) { return 2; } int h(int (*)[2]) { return 1; } int h(const int (*)[2]) { return 2; } int i(int (&)[2]) { return 1; } int i(const int (&)[2]) { return 2; }
template <class T> struct Box { T t; T ar[2]; int f() const { return a(&t) * 10 + a(ar); } int f() { return a(&t) * 10 + a(ar); } T *p() { return &t; } const T *p() const { return &t; } };
struct Der : V { int f() const { return a(&n) * 10 + a(d); } int f() { return a(&n) * 10 + a(this->d); } };
int main() {
  N n = {}, m = {}; n.next = &m; const N &cn = n; printf("%d %d %d %d\n", n.w(), cn.w(), a(&n.nx()->v), a(&cn.nx()->v));
  S2 s = {}; const S2 &r = s; printf("%d%d%d%d%d%d\n", a(&r.u.i), a(&r.q), g(r.c), g(r.s), h(r.arr), h(s.arr)); printf("%d%d%d%d%d\n", a(r.arr[1]), a(&r.arr[1][0]), i(r.arr[0]), i(s.arr[0]), a(*r.arr));
  Box<int> b = {}; const Box<int> &cb = b; printf("%d %d %d %d %d\n", b.f(), cb.f(), a(b.p()), a(cb.p()), a(&cb.t)); Box<const int> bc = { 1, { 2, 3 } }; printf("%d %d\n", a(&bc.t), a(bc.ar));
  Der d = {}; const Der &cd = d; printf("%d %d %d %d\n", d.f(), cd.f(), a(&cd.n), a(cd.begin())); const V vs[2] = {}; const V *vp = vs; printf("%d %d %d\n", a(&vs[1].n), a(&vp[1].n), a(vp->d + 1));
  for (const V &v : vs) printf("%d", a(&v.n)); auto l = [n](int k) { return a(&n.v); }; auto l2 = [n](int k) mutable { return a(&n.v); }; auto l3 = [&n](int k) { return a(&n.v); }; printf(" %d %d %d\n", l(1), l2(1), l3(1)); return 0; }
