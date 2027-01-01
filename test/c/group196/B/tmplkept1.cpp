// valid texts of templates that nothing makes: no error of theirs (1.6.214)
struct S { int v; void m(); int operator[](int) const; S &operator+=(int); template <class U> U get() const; };
int g(int); double g(double); struct P { P(int); operator int() const; }; int h(P); int hd(const char *, int = 3); void va(int, ...);
enum class E { a, b }; E ef(); namespace n { int q(int); struct Z { static int s; static int sf(int); }; }
template <class T> int f1(T t) { int x = 'a'; long y = x; const char *s = "a"; bool b = s; S o; o += 3; return o[2] + h(3) + hd("x") + (int)ef() + n::q(1) + n::Z::sf(n::Z::s) + (b ? 1 : 0) + y; }
template <class T> struct A { T t; int k = 3; A() : k(4) {} int m() { return k + g(1) + this->k; } static int st(int q) { return q; } int u() const { A a; return a.k + st(3); } void w(); };
template <class T> void A<T>::w() { k = 3; S o; o.m(); int i = o.get<int>(); auto l = [&](int j) { return i + j + k; }; l(2); va(1, 2.5, "x"); switch (i) { case 1: { int k = 2; (void)k; break; } default: ; } }
template <class T, int N> T f3(T (&a)[N]) { T r = a[0]; int c[4] = {1, 2}; for (int i = 0; i < 4; ++i) { int i2 = c[i]; r += i2; } while (true) { break; } goto end; end: return r; }
template <class... Ts> int f4(Ts... ts) { int n2 = sizeof...(ts); P p = 3; int z = p; int *q = nullptr; const int &rr = 3; try { throw 3; } catch (int e) { return e; } return n2 + z + rr + (q == nullptr); }
template <class T> struct B : A<T> { int m2() { return this->k; } using X = int; X x() { X y = 3; return y; } friend int fr(B b) { return b.k; } enum { c1 = 3 }; int arr[c1]; int ca() { return arr[c1 - 1]; } };
int main() { return 0; }
struct Base { virtual ~Base(); virtual int vf() = 0; protected: int pr; }; struct Der : Base { int vf() override { return pr; } };
template <class T> struct Holder { using type = T; typedef int ival; enum K { k1, k2 }; static const int N = 4; struct In { int a; ival b; }; In in; K kk;
  ival get() { In i = {1, 2}; kk = k2; if (kk == k1) return i.a; Base *b = new Der; int r = b->vf(); delete b; int arr[N]; arr[0] = N; return r + arr[0] + in.b; }
  template <class U> int conv(U u) { ival q = 3; return q + (int)u; } operator bool() const { return kk; } Holder &self() { return *this; } bool operator==(const Holder &o) const { return kk == o.kk && in.a == o.in.a; } };
template <class T> int usesh(T t) { Holder<int> h; h.in.a = 1; Holder<int>::ival v = h.get(); Holder<int>::type w = 2; if (h) v++; h.self().kk = Holder<int>::k1; return v + w + h.conv(2.5) + (h == h) + f4(1, 2) + f1(3); }
template <class T> T gl = T(3); template <class T> using Al = Holder<T>; int gi; const char *gs[] = {"a", "b"}; extern int fwd(int); struct Fw; Fw *mk();
template <class T> int misc(T t) { Al<int> a; int *p = &gi; p[0] = 1; const char *c = gs[1]; char ch = c[0]; ch = 'b'; ch += 1; unsigned u = -1; long l = 1L << 40; float f = 1.5; f = 2; double d = f; void *vp = p; p = (int *)vp; Fw *q = mk(); q = nullptr; bool b = p; b = !q; auto x = 3; auto y = x + 1; decltype(x) z = y; static int cnt = 0; cnt++; int m[2][2] = {{1, 2}, {3, 4}}; int (*fp)(int) = fwd; fp = &fwd; int r = fp(1) + (*fp)(2); int &ref = r; ref = 4; const int &cr = ref; r = cr ? 1 : 2; struct L { int a; int s() const { return a; } } lo = {1}; r += lo.s(); throw r; do { r--; } while (r); switch (r) { case 1: case 2: break; default: return 0; } unsigned char uc = 'a'; uc = uc + 1; return gl<int> + z + m[1][0] + sizeof(T) + (int)l + (int)d + u; }
template <> int misc<char>(char t) { return 1; } template <class T> auto au(T t) { int k = 1; return k; } template <class T> void nn() noexcept(true) { int k[3]; for (int e : k) { e = 1; continue; } int n = sizeof k / sizeof k[0]; (void)n; asm(""); }

