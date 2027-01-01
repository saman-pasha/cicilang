template <class T> struct V { typedef T type; };
template <class T> V<V<T>> m(T::x y, V<T> z);
template <class T> void n(V<T> z, T::x y);
template <class T> V<T> o(T::x y);
template <class T> void p(T::x y);
template <class T> struct W {
  V<T> f(T::x a);
  V<V<T>> g(T::x a) const;
  void h(V<T> b, T::x a); };
int main() { }
