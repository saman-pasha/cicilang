// the heads of templates: defaults, packs, redeclarations and member templates
template <class T = int, class U> struct D2 {};
template <class T, class U = int> struct D4; template <class T = int, class U> struct D4 {}; D4<> d4;
template <class T = int, class U> using A1 = T;
template <class T = int,
  int N, class V = T> constexpr int v1 = 3;
template <class T = int, class U> void ok1(U);
template <class T = int, class... U> struct Ok2 {};
template <class... T, class U> struct D3 {};
template <class... T,
  class U = int> struct D5 {};
template <class... T, class U> void ok3(U);
template <class... T, class U> using A2 = U;
template <int... M, int N> int v2 = N;
template <class T, class U> struct Sp; template <class... T, class U> struct Sp<U, D3<T...>> {};
template <class T = int> struct Sp<T, int> {};
template <class T = int> void fr(T); template <class T = int> void fr(T) {}
template <class T = int> struct cr; template <class T = int> struct cr {};
template <class T> struct X1; template <class T, class U> struct X1; template <> struct X1<int> {};
template <class T> void ok4(T); template <class T, class U> void ok4(T, U); template <class T, class U = int> void ok4(T *);
namespace n { template <class T = int> struct cr {}; } template <template <class> class A = cr, class B> struct C1;
struct S { template <class T> virtual void f(T);
  template <class T> ~S(); template <class T> S(T); template <class T> static void g(T); template <class T = int> int h(); template <class T, class U> int h(); };
