// what C++ takes twice: overloads by their qualifiers, their references, their templates, a type given again, scopes of their own (1.6.196)
#include <cstdio>
enum { X1 }; namespace a { enum { X1 = 5, X2 }; } namespace a { typedef int T; typedef int T; } namespace { enum { X2 = 9 }; int an = 3; } namespace b { int an = 4; }
typedef int I; typedef I I; typedef int I; using J = I; using J = int; struct F; struct F; struct F { int v; }; struct F; typedef struct F F; typedef struct TT { int q; } TT; typedef struct TT TT;
template <class T> struct P; template <class T> struct P; template <class T> struct P { static int n() { return 1; } }; template <> struct P<int> { static int n() { return 2; } }; template <class T> struct P<T *> { static int n() { return 3; } };
template <class T> int t(T) { return 1; } template <class T> int t(T *) { return 2; } template <class T, class U> int t(T, U) { return 3; } template <int N> int t() { return N; } template <class T> int t() { return sizeof(T); }
struct S {
  int n; enum { A = 1, B }; enum class K { A, B }; enum class K2 { A, B }; typedef int T;
  int a() { return 1; } int a() const { return 2; } int a(int) { return 3; } int a(const char *) { return 5; } int a(char *) { return 6; } int a(int &&, int) { return 7; }
  int r() & { return 1; } int r() && { return 2; } int r() const & { return 3; }
  template <class T> int m(T) { return 1; } template <class T> int m(T *) { return 2; } template <class T, int N> int m() { return N; } template <int N> int m() { return N + 1; } int m(int) { return 9; }
  S() : n(0) { } S(int v) : n(v) { } S(const S &o) : n(o.n) { } S(S &&o) : n(o.n) { } S &operator=(const S &) = default; S &operator=(S &&) = default;
  operator int() const { return n; } operator long() const { return n; } int operator[](int) { return 1; } int operator[](int) const { return 2; } S &operator++() { return *this; } S operator++(int) { return *this; }
  struct N; struct N { int z; }; int N2; struct N2 { int y; }; friend int fr(S &) { return 1; } friend int fr(const S *) { return 2; }
};
struct D : S { using S::a; int a(long) { return 8; } int a(int) { return 10; } int n; };
int ov(int) { return 1; } int ov(long) { return 2; } int ov(int); int ov(int);
int main() {
  S s(4); const S cs(5); D d; typedef int T; { typedef long T; enum { X1 = 7 }; T q = X1; struct L { int a; } l = { 1 }; { struct L { int b; } l2 = { 2 }; q += l2.b; } std::printf("%ld %d\n", q, l.a); }
  struct stat { int k; }; stat stat = { 3 }; char buf[2] = "x";
  std::printf("%d %d %d %d %d %d %d\n", s.a(), cs.a(), s.a(1), s.a("x"), s.a(buf), s.r(), S(1).r());
  std::printf("%d %d %d %d %d\n", s.m('x'), s.m(&s), s.m<int, 3>(), s.m<4>(), s.m(1));
  std::printf("%d %d %d %d %d %d %d\n", P<char>::n(), P<int>::n(), P<char *>::n(), t(1), t(&s), t(1, 2), t<6>());
  std::printf("%d %d %d %d %d %d %d\n", (int)a::X1, (int)X1, (int)X2, an, b::an, d.a(1), d.a(1L));
  std::printf("%d %d %d %d %d\n", s[0], cs[0], fr(s), fr(&s), stat.k + (int)sizeof(struct stat) + (int)sizeof(T)); return 0;
}
