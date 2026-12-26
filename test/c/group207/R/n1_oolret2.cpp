#include <cstdio>
typedef int myint; template <class T, class U = int> struct S { typedef T vt; typedef const T *cp; using W = S; T a; U b; vt g(); T h(); vt i(); W w(); S x(); vt k(vt); cp p(); const T *q(); T *r(); const vt &cr() const; myint m(); int m2(); T &mm(); U u(); template <class V> V t(V v); static T st(); operator vt(); const vt cv(); static const int &sr; static int &sr2; static constexpr const int &sr3 = 4; };
template <class A, class B> typename S<A, B>::vt S<A, B>::g() { return a; }
template <class T, class U> T S<T, U>::h() { return a; }
template <class T, class U> auto S<T, U>::i() -> vt { return a; }
template <class T, class U> S<T, U> S<T, U>::w() { return *this; }
template <class T, class U> auto S<T, U>::x() -> S { return *this; }
template <class T, class U> T S<T, U>::k(vt v) { return v; }
template <class T, class U> const T *S<T, U>::p() { return &a; }
template <class T, class U> typename S<T, U>::cp S<T, U>::q() { return &a; }
template <class T, class U> T *S<T, U>::r() { return &a; }
template <class T, class U> const T &S<T, U>::cr() const { return a; }
template <class T, class U> int S<T, U>::m() { return 1; }
template <class T, class U> myint S<T, U>::m2() { return 2; }
template <class T, class U> T &S<T, U>::mm() { return a; }
template <class A, class B> B S<A, B>::u() { return b; }
template <class T, class U> template <class V> V S<T, U>::t(V v) { return v; }
template <class T, class U> T S<T, U>::st() { return 5; }
template <class T, class U> S<T, U>::operator typename S<T, U>::vt() { return a; }
template <class T, class U> const T S<T, U>::cv() { return a; }
int gi = 8; template <class T, class U> const int &S<T, U>::sr = gi; template <class T, class U> int &S<T, U>::sr2 = gi; template <class T, class U> constexpr const int &S<T, U>::sr3;
struct K { static const int &a; static constexpr const int &b = 3; static int &c; typedef int &R; static R d; }; const int &K::a = 6; constexpr const int &K::b; int &K::c = gi; K::R K::d = gi;
extern int &er; int &er = gi;
int main() { S<int> s = { 3, 4 }; std::printf("%d %d %d %d %d %d %d %d\n", s.g(), s.h(), s.i(), s.w().a, s.x().b, s.k(9), *s.p(), *s.q());
  std::printf("%d %d %d %d %d %d %d %d %d\n", *s.r(), s.cr(), s.m(), s.m2(), s.mm(), s.u(), s.t(6), s.st(), s.cv()); std::printf("%d %d %d %d %d %d %d %d\n", s.sr, s.sr2, s.sr3, K::a, K::b, K::c, K::d, er); return 0; }
