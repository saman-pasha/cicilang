// a variable template over a class template's own typedef: at the definition it is no constant, and no object
extern "C" int printf(const char *, ...);
template <class T> struct Pad { T v; char first_pad; };
template <class T> inline const unsigned long dsz = __builtin_offsetof(Pad<T>, first_pad);
template <class T> constexpr int sz = sizeof(T);
template <class A> struct Traits { using type = A; };
template <class T> struct Layout {
  using pointer = typename Traits<T>::type;
  static constexpr int K = dsz<pointer>;
  static const int J = sz<pointer> * 10;
  enum { E = sz<pointer> + 100, F = dsz<pointer> };
  static_assert(sz<pointer> == sizeof(T), "x");
  int k = dsz<pointer>;
  int b : sz<pointer>;
  int j; int m[sz<pointer>][2];
  Layout() : b(0), j(sz<pointer>) {}
  template <int N = sz<pointer>> int f() { return N; }
  int g(int a = sz<pointer>) { return a; }
  int h() { pointer q[sz<pointer>]; return sizeof q; }
};
template <class T, int N = sz<typename Traits<T>::type>> struct D { char c[N]; };
template <class T> struct U { using pointer = typename Traits<T>::type; D<pointer> d; char e[sizeof(D<pointer>) + dsz<pointer>]; };
template <class T> void go() { Layout<T> l; printf("%d %d %d %d %d %d %d %d %d %d %d\n", l.K, l.J, (int) l.E, (int) l.F, l.k, l.j, (int) sizeof l.m, l.template f<>(), l.g(), l.h(), (int) sizeof(U<T>)); }
int main() { go<int>(); go<char>(); go<double>(); go<short>(); return 0; }
