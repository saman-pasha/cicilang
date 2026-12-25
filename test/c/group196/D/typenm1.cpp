// a dependent name with no `typename' where a type alone can stand: C++20's extension before C++20
template <class T> struct V { typedef T x; };
template <class T> T::x k();
template <class T> struct S { T::x m; T::x n(); void o(T::x a);
  using U = T::x; typedef T::x W; static T::x st; const T::x &r(int, const T::x *p) const; int w : T::n; int z = T::n; bool gt = 1 > T::n; virtual T::x v() = 0;
  void body() { typename T::x y; T::f(); int k = T::n * 2; T::n * k; (void) T::n; if (T::n) return; V<typename T::x> vv; } T::x last; };
template <class T> using A = T::x;
template <class T> int o() { return static_cast<T::x>(3); }
template <class T> auto p() -> T::x;
template <class T> void q() { auto z = new T::x; auto zz = new T::x[3]; using L = T::x; typedef T::x M; }
template <class T, class U = T::x> struct D {}; template <class T, int N = T::n> struct D2 {};
template <class T> struct B : T::x {}; template <class T> struct B2 : public T::x, private T::y { T::z q; B2() : T::x() {} };
template <class T, T::x N> struct E {};
template <class T> T::x gv = 0;
template <class T> struct Q { template <class U> void f(U::t a) { typename U::x b; } template <class U> U::r g(); T::x *h; operator T::x(); friend T::x fr(T); enum { a = T::n }; T::x arr[T::n]; };
template <class T> typename T::x S<T>::n() { return 1; } template <class T> T::x &S2(T *);
int main() { return 0; }
