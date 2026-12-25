// specializations of what is no template, beside those that are
template <> struct F1<int> {};
template <> class F2<int, 3>;
template <class T> struct F3<T *> {};
template <> union F4<char> { int a; };
template <> int F5<int>;
template <> void f6<int>(int) {}
template <> void f7(int) {}
struct N1; template <> struct N1<int> {};
template <class T> struct G1; template <> struct G1<int> { int a; }; template <class T> struct G1<T *>; template <class T> int g2 = 1; template <> int g2<int> = 2; template <class T> int g2<T *> = 3;
namespace n { template <class T> struct G3 {}; template <> struct G3<int>; template <> struct G4<int>; } template <> struct n::G3<char> {}; using n::G3; template <> struct n::G3<long> {};
struct S { template <class T> struct I {}; template <class T> struct I<T *> {}; template <class T> void m(T); }; template <> struct S::I<int> {}; template <> void S::m<int>(int) {}
G1<int> a; int k = a.a + g2<int> + g2<int *>;
