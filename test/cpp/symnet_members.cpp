// the adjusted parameters of a class's members, of a class template's and a namespace's, a member template's instance, a template's array bound (1.6.171): each function is declared or defined once and used once, so that the unit names its symbol;
// test/symnet.sh lists the symbols of the unit, which the driver gate holds to clang++'s, test/cpp/symnet.syms
struct S { int a; };
typedef int fn_t(int); typedef int A3[3]; typedef const S CS;
struct K {
  K(const int, int[2], fn_t); K(const K *const); ~K();
  int m1(const int, int[], int (int)) const; int m2(CS, A3, fn_t *) volatile; static int s1(const char *const, const char[], char *const[]);
  K &operator+=(const int); int operator()(const S, S[1]) const; int operator[](const unsigned long) const; operator const int *() const;
  template<class T> int mt(const T, T[2], T (T)) { return 0; }
  virtual int v1(const int, int[4]);
};
template<class T> struct W { int w1(const T, T[2], T (*)(const T)); static int w2(const T *const, const int); W(const T); };
template<class T> int ft(const T a, T b[2], T c(T), const T *const d) { return 0; }
template<class T, int N> int fa(T (&)[N], const T[N], T[N][2]) { return N; }
int operator+(const S, const S); int operator-(const S &, const int); int operator*(S[2], const S);
namespace n { struct Q { int q1(const Q, Q[2], int (Q)); }; int nf(const Q, Q[], void (const int)); template<class T> int nt(const T, T[1]) { return 1; } }
int lam() { auto l = [](const int a, int b[2], int c(int)) { return a; }; int z[2]; return l(1, z, nullptr); }
int ret1(const int); const int ret2(int); int (*ret3(const int, int[2]))(const int, int[3]);
void vf(void (*)(const int, int[2], int (int)), void (&)(const S, S[1]), void (K::*)(const int, int[2]));
void vg(const S, S *);
int main() { S s{}; S sa[2]; int a[4]; int a2[4][2]; fn_t *f = nullptr; K k(1, a, f); K k2(&k); const char *cc = ""; char *av[1]; W<int> w(1); W<S> ws(s); n::Q q{}; n::Q qa[2];
  return k.m1(1, a, f) + const_cast<volatile K &>(k).m2(s, a, f) + K::s1(cc, cc, av) + (k += 1).m1(1, a, f) + k(s, sa) + k[1] + *static_cast<const int *>(k) + k.mt(1, a, f) + k.v1(1, a)
    + w.w1(1, a, nullptr) + W<int>::w2(a, 1) + ws.w1(s, sa, nullptr) + ft(1, a, f, a) + ft<S>(s, sa, nullptr, sa) + fa(a, a, a2) + (s + s) + (s - 1) + (sa * s)
    + q.q1(q, qa, nullptr) + n::nf(q, qa, nullptr) + n::nt(1, a) + n::nt(q, qa) + lam() + ret1(1) + ret2(2) + ret3(1, a)(2, a) + (vf(nullptr, vg, nullptr), 0); }
