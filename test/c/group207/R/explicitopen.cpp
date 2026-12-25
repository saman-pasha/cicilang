template <class T, class U> inline constexpr bool conv = __is_convertible(T, U); template <class T, class U> inline constexpr bool ctb = __is_constructible(T, U);
template <class T> struct E1 { T v; template <class U = T> explicit(!conv<U, T>) E1(U &&u) : v(static_cast<U &&>(u)) {} };
template <class T> struct E2 { T v; template <class U> E2(U &&u) : v(static_cast<U &&>(u)) {} };
template <class T> struct E3 { T v; template <class U> requires(ctb<T, U>) E3(U &&u) : v(static_cast<U &&>(u)) {} };
template <class T> struct E4 { T v; template <class U> requires(ctb<T, U>) explicit(!conv<U, T>) E4(U &&u) : v(static_cast<U &&>(u)) {} };
template <class T> struct E5 { T v; template <class U> requires(!__is_same(E5, __remove_cvref(U))) E5(U &&u) : v(static_cast<U &&>(u)) {} };
template <class T> struct E6 { T v; template <class U> requires(!__is_same(E6, __remove_cvref(U)) && ctb<T, U>) E6(U &&u) : v(static_cast<U &&>(u)) {} };
E1<int> e1 = 4;
E2<int> e2 = 4;
E3<int> e3 = 4;
E4<int> e4 = 4;
E5<int> e5 = 4;
E6<int> e6 = 4;
int main() { }
