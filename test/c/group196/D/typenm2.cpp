// ... and in a function, where an expression can stand: an error
template <class T> struct V { typedef T x; };
template <class T> void f() { T::x y; }
template <class T> void h() { const T::x y = 1; }
template <class T> void j() { for (T::x i = 0; i < 3; i++) ; }
template <class T> T::x k();
template <class T> struct S { T::x m; T::x n(); void o(T::x a); using U = T::x; typedef T::x W; static T::x st; };
template <class T> using A = T::x;
template <class T> int m() { return sizeof(T::x); }
template <class T> int o() { return static_cast<T::x>(3); }
template <class T> auto p() -> T::x;
template <class T> void q() { T::x y(3);
  auto z = new T::x; }
template <class T> void r(T t) { T::x::y z; T::x; T::x(3); static T::x w; }
template <class T, class U = T::x> struct D {};
template <class T> struct B : T::x {};
template <class T, T::x N> struct E {};
template <class T> T::x gv = 0;
