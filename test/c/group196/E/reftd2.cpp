extern "C" int printf(const char *, ...);
typedef int &IR; typedef const int &CR; using RV = int &&; struct S { int a; S(int k) : a(k) {} }; typedef S &SR; typedef const S &CSR; typedef S &&SV;
IR ff(IR a) { a += 1; return a; } int fc(CR a) { return a + 1; } int fv(RV a) { return a + 2; } int fs(CSR s) { return s.a; } int fs(SV s) { return s.a * 100; } IR (*fp)(IR) = ff; typedef IR FT(IR); FT *fq = ff; typedef IR (*FP)(IR); FP fz = ff;
template <class T> struct Tr { typedef T &ref; typedef const T &cref; ref r; Tr(ref x) : r(x) {} ref get() const { return r; } cref cget() const { return r; } void set(cref v) { r = v; } }; template <class T> typename Tr<T>::ref gg(typename Tr<T>::ref x) { return x; }
template <class T> void sw(T &a, T &b) { typedef T &R; R x = a; T t = x; a = b; b = t; }
struct It { typedef int &reference; int *p; reference operator*() const { return *p; } It &operator++() { ++p; return *this; } bool operator!=(const It &o) const { return p != o.p; } typedef int V; reference at(int i); }; It::reference It::at(int i) { return p[i]; }
struct Rg { int d[3]; It begin() { return It{d}; } It end() { return It{d + 3}; } };
int main() { int k = 1; S s(7); IR a = k; a = 2; CR b = k; RV c = 5; c++; SR sr = s; sr.a = 8; int ar[2] = {1, 2}; for (IR x : ar) x *= 3; ff(k)++; fp(k); (*fq)(k); fz(k); static_cast<IR>(k) += 1; ((IR)k) += 1;
 Tr<int> t(k); t.get() += 10; t.set(t.cget() + 1); gg<int>(k) += 1; int u = 3; sw(k, u); Rg rg{{1, 2, 3}}; int n = 0; for (int &x : rg) n += ++x; auto l = [](IR z) -> IR { z++; return z; }; l(u)++; const IR cc = u; cc++; try { throw 4; } catch (IR e) { n += e; }
 It it{ar}; it.at(1) += 1; printf("%d %d %d %d %d %d %d %d %d %d %d %d %d\n", k, a, b, c, s.a, ar[0], ar[1], fc(k), fv(3), fs(s), fs(S(2)), u, n); return 0; }
