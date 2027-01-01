template <class T, class U> constexpr bool conv = __is_convertible(T, U);
struct X { int v; explicit X(int k) : v(k) {} };
template <class T> struct Opt { T t;
  template <class U = T> explicit(!conv<U, T>) Opt(U &&u) : t(static_cast<U &&>(u)) {} };
Opt<X> a(3);
Opt<X> b = 4;
